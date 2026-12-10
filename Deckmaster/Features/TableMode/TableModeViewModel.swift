import Foundation
import Observation

/// Table mode: the Duo half open on the table like a laptop. Casual and
/// testing matches take one tap; a tournament round is played game by game
/// and saves itself once a side wins two, as on the watch.
@Observable
final class TableModeViewModel {
    /// Nil when there's no deck to log with.
    let deckID: UUID?
    private(set) var destinations: [QuickLogDestination] = [.casual]
    /// Changing it lets go of the last match's Undo, which belongs to the
    /// destination it was saved to.
    var destination: QuickLogDestination = .casual {
        didSet {
            guard destination != oldValue else { return }
            confirmation = nil
            loadRound()
        }
    }

    /// The tournament's round in progress; nil for casual and testing.
    private(set) var round: TableRound?
    /// The number the round in progress will take.
    private(set) var roundNumber: Int?
    private(set) var confirmation: TableModeConfirmation?
    private(set) var actionError: LocalizedStringResource?
    private var quickOpponent: ArchetypeChoice?
    private var quickWentFirst: Bool?

    private let prepareMatch: PrepareMatchUseCase
    private let logMatch: QuickLogMatchUseCase
    private let logRound: LogRoundUseCase
    private let deleteMatch: DeleteMatchUseCase
    private let rounds: any TableRoundStoring

    /// Without a deck, the last one played. The preferred destination wins
    /// when the deck can still log to it, else its testing session, then its
    /// tournament, then casual.
    init(
        deckID: UUID?,
        preferred: QuickLogDestination?,
        prepareMatch: PrepareMatchUseCase,
        listDestinations: QuickLogDestinationsUseCase,
        logMatch: QuickLogMatchUseCase,
        logRound: LogRoundUseCase,
        deleteMatch: DeleteMatchUseCase,
        rounds: any TableRoundStoring
    ) {
        self.prepareMatch = prepareMatch
        self.logMatch = logMatch
        self.logRound = logRound
        self.deleteMatch = deleteMatch
        self.rounds = rounds
        let deckID = deckID ?? (try? prepareMatch.execute(deckID: nil, tournamentID: nil, now: .now))?.deckID
        self.deckID = deckID
        if let deckID {
            destinations = (try? listDestinations.execute(deckID: deckID)) ?? [.casual]
        }
        destination = preferred.flatMap { destinations.contains($0) ? $0 : nil } ?? destinations.first ?? .casual
        loadRound()
    }

    convenience init(deckID: UUID?, preferred: QuickLogDestination?, dependencies: AppDependencies) {
        self.init(
            deckID: deckID,
            preferred: preferred,
            prepareMatch: PrepareMatchUseCase(play: dependencies.play),
            listDestinations: QuickLogDestinationsUseCase(shortcuts: dependencies.shortcuts),
            logMatch: QuickLogMatchUseCase(play: dependencies.play),
            logRound: LogRoundUseCase(play: dependencies.play),
            deleteMatch: DeleteMatchUseCase(play: dependencies.play),
            rounds: dependencies.tableRounds
        )
    }

    /// Kept in the round for a tournament, so it survives leaving Table mode.
    var opponent: ArchetypeChoice? {
        get {
            guard let round else { return quickOpponent }
            return round.progress.opponent.map { ArchetypeChoice(id: $0.id, name: $0.name) }
        }
        set {
            if var round {
                round.progress.opponent = newValue.map { WatchArchetype(id: $0.id, name: $0.name) }
                save(round)
            } else {
                quickOpponent = newValue
            }
        }
    }

    /// Guessed after each game, as on the iPhone: the loser usually goes first.
    var wentFirst: Bool? {
        get { round.map(\.progress.nextWentFirst) ?? quickWentFirst }
        set {
            if var round {
                round.progress.nextWentFirst = newValue
                save(round)
            } else {
                quickWentFirst = newValue
            }
        }
    }

    var canUndo: Bool {
        confirmation != nil || round?.progress.games.isEmpty == false
    }

    // MARK: - Logging

    /// A game of the round, or a whole match for casual and testing.
    func log(_ result: MatchResult) {
        if var round {
            let before = round
            round.progress.add(result)
            if round.progress.isDecided {
                finish(round, restoring: before)
            } else {
                confirmation = nil
                save(round)
            }
        } else {
            logOneTap(result)
        }
    }

    /// Ends the round with the games played, as time running out does.
    func callTime() {
        guard let round else { return }
        finish(round, restoring: round)
    }

    /// The last saved match, else the round's last game.
    func undo() {
        if let confirmation {
            do {
                try deleteMatch.execute(matchID: confirmation.matchID)
                self.confirmation = nil
                actionError = nil
                if let restoring = confirmation.restoring {
                    save(restoring)
                    refreshRoundNumber()
                }
            } catch {
                actionError = userMessage(for: error)
            }
        } else if var round, !round.progress.games.isEmpty {
            round.progress.removeLastGame()
            save(round)
        }
    }

    /// Moves on from a saved round's confirmation to the next round. The
    /// match stays saved; only Undo's hold on it goes.
    func startNextRound() {
        confirmation = nil
    }

    /// A round was just saved and the next one hasn't started.
    var isBetweenRounds: Bool {
        confirmation?.gameScore != nil && round?.progress.isUntouched != false
    }

    // MARK: - Timer

    func startTimer() {
        guard var round else { return }
        round.timerEndsAt = .now.addingTimeInterval(TableRound.Constants.length)
        save(round)
    }

    func resetTimer() {
        guard var round else { return }
        round.timerEndsAt = nil
        save(round)
    }

    // MARK: - Private

    private func logOneTap(_ result: MatchResult) {
        guard let deckID else { return }
        let entry = QuickLogEntry(deckID: deckID, destination: destination, result: result, wentFirst: quickWentFirst, opponent: quickOpponent)
        do {
            let matchID = try logMatch.execute(entry, now: .now)
            confirmation = TableModeConfirmation(matchID: matchID, result: result, gameScore: nil, restoring: nil)
            actionError = nil
            quickWentFirst = Self.nextWentFirst(after: result)
        } catch {
            actionError = userMessage(for: error)
        }
    }

    /// Saves the round as a match and starts the next one, keeping the timer
    /// out of it: the next round's clock starts when its pairing does.
    private func finish(_ round: TableRound, restoring before: TableRound) {
        do {
            let matchID = try logRound.execute(round.progress, now: .now)
            let result = MatchResultRule.result(from: round.progress.games) ?? .tie
            confirmation = TableModeConfirmation(matchID: matchID, result: result, gameScore: round.progress.score, restoring: before)
            actionError = nil
            save(TableRound(tournamentID: round.tournamentID, deckID: round.progress.deckID))
            refreshRoundNumber()
        } catch {
            actionError = userMessage(for: error)
        }
    }

    private func save(_ round: TableRound) {
        self.round = round
        rounds.save(round)
    }

    private func loadRound() {
        guard case .tournament(let tournament) = destination, let deckID else {
            round = nil
            roundNumber = nil
            return
        }
        round = rounds.round(tournamentID: tournament.id) ?? TableRound(tournamentID: tournament.id, deckID: deckID)
        refreshRoundNumber()
    }

    private func refreshRoundNumber() {
        guard let round else { return }
        roundNumber = (try? prepareMatch.execute(deckID: nil, tournamentID: round.tournamentID, now: .now))?.round
    }

    private static func nextWentFirst(after result: MatchResult) -> Bool? {
        switch result {
        case .loss: true
        case .win: false
        case .tie: nil
        }
    }
}
