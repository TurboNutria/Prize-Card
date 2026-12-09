import Foundation
import Observation

/// Logs a deck's matches. Casual and testing take one tap; a tournament
/// round is played game by game and saves itself once a side wins two.
/// Either way Undo stands while the match is still on the watch.
@Observable
final class DeckViewModel {
    private enum Constants {
        /// Undo goes a little before the match leaves, so a last-moment tap still works.
        static let undoMargin: TimeInterval = 0.5
        /// The buttons come back ignoring taps this long, so a tap meant for
        /// Undo doesn't log another match.
        static let lockAfterConfirmation = Duration.milliseconds(700)
    }

    /// What the confirmation says after a match is logged.
    struct Logged: Equatable {
        let matchID: UUID
        let result: MatchResult
        /// The destination's record with the match in it.
        let record: WinLossRecord
        /// A round's games: "2–1". Nil for a one-tap match.
        let gameScore: WinLossRecord?
    }

    let deckID: UUID
    var destination: WatchDestination
    private(set) var logged: Logged?
    private(set) var resultsAreLocked = false
    private var quickOpponent: WatchArchetype?
    private var quickWentFirst: Bool?
    private let session: WatchSession
    /// What a finished round goes back to if it's undone.
    @ObservationIgnored private var roundBeforeLogging: RoundProgress?
    @ObservationIgnored private var dismissTask: Task<Void, Never>?

    init(deckID: UUID, destination: WatchDestination?, session: WatchSession) {
        self.deckID = deckID
        self.session = session
        self.destination = destination ?? .casual
        if destination == nil, let first = destinations.first {
            self.destination = first
        }
    }

    var snapshot: WatchSnapshot? {
        session.current
    }

    var deck: WatchDeck? {
        snapshot?.deck(deckID)
    }

    /// Testing first, then the tournament, then casual.
    var destinations: [WatchDestination] {
        session.current?.destinations(for: deckID) ?? [.casual]
    }

    func event(for destination: WatchDestination) -> WatchEvent? {
        session.current?.event(destination.eventID)
    }

    func title(for destination: WatchDestination) -> LocalizedStringResource {
        let name = event(for: destination)?.name ?? ""
        return switch destination {
        case .casual: .deckCasualOption
        case .testing: .deckTestingOption(name)
        case .tournament: .deckTournamentOption(name)
        }
    }

    /// The event's record for testing and tournaments; the deck's for casual.
    var destinationRecord: WinLossRecord? {
        event(for: destination)?.record ?? deck?.record
    }

    // MARK: - Round

    private var tournamentID: UUID? {
        if case .tournament(let id) = destination { id } else { nil }
    }

    /// The tournament's round in progress; nil for casual and testing.
    var round: RoundProgress? {
        tournamentID.map { session.round(tournamentID: $0, deckID: deckID) }
    }

    /// Kept in the round for a tournament, so it survives the app closing.
    var opponent: WatchArchetype? {
        get { round.map(\.opponent) ?? quickOpponent }
        set {
            if var round {
                round.opponent = newValue
                session.save(round)
            } else {
                quickOpponent = newValue
            }
        }
    }

    /// For a tournament, the next game's turn, guessed after each game.
    var wentFirst: Bool? {
        get { round.map(\.nextWentFirst) ?? quickWentFirst }
        set {
            if var round {
                round.nextWentFirst = newValue
                session.save(round)
            } else {
                quickWentFirst = newValue
            }
        }
    }

    /// The deck's record against the chosen opponent, when it has one.
    var matchup: WinLossRecord? {
        guard let opponent else { return nil }
        return deck?.matchups[opponent.id]
    }

    /// Ends the round when a side has two.
    func logGame(_ result: MatchResult) {
        guard var round else { return }
        let before = round
        round.add(result)
        if round.isDecided {
            finish(round, restoring: before)
        } else {
            session.save(round)
        }
    }

    /// Ends the round with the games played, as time running out does.
    func callTime() {
        guard let round else { return }
        finish(round, restoring: round)
    }

    func discardRound() {
        guard let tournamentID else { return }
        session.discardRound(tournamentID: tournamentID)
    }

    // MARK: - One tap

    func log(_ result: MatchResult) {
        guard let deck else { return }
        let match = WatchLoggedMatch(
            id: UUID(),
            date: .now,
            deckID: deck.id,
            deckName: deck.name,
            destination: destination,
            games: [GameRecord(result, wentFirst: quickWentFirst)],
            result: result,
            opponent: quickOpponent
        )
        session.log(match)
        confirm(match, gameScore: nil)
        quickOpponent = nil
        quickWentFirst = nil
    }

    // MARK: - Undo

    /// The logged match while it's still on the watch, or the round's last game.
    var canUndo: Bool {
        logged != nil || round?.games.isEmpty == false
    }

    func undo() {
        if let logged {
            if session.undo(logged.matchID), let roundBeforeLogging {
                session.save(roundBeforeLogging)
            }
            roundBeforeLogging = nil
            dismissTask?.cancel()
            self.logged = nil
            resultsAreLocked = false
        } else if var round, !round.games.isEmpty {
            round.removeLastGame()
            session.save(round)
        }
    }

    private func finish(_ round: RoundProgress, restoring before: RoundProgress) {
        guard let deck else { return }
        let match = round.match(id: UUID(), date: .now, deckName: deck.name)
        session.discardRound(tournamentID: round.tournamentID)
        session.log(match)
        roundBeforeLogging = before
        confirm(match, gameScore: round.score)
    }

    private func confirm(_ match: WatchLoggedMatch, gameScore: WinLossRecord?) {
        logged = Logged(matchID: match.id, result: match.result, record: destinationRecord ?? WinLossRecord([match.result]), gameScore: gameScore)
        scheduleDismiss()
    }

    /// The confirmation goes just before Undo can no longer stop the match leaving.
    private func scheduleDismiss() {
        dismissTask?.cancel()
        dismissTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(WatchOutbox.Constants.undoWindow - Constants.undoMargin))
            guard !Task.isCancelled, let self else { return }
            logged = nil
            roundBeforeLogging = nil
            resultsAreLocked = true
            try? await Task.sleep(for: Constants.lockAfterConfirmation)
            resultsAreLocked = false
        }
    }
}
