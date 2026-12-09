import Foundation
import Observation

/// One tap logs a match with the chosen destination, opponent and turn,
/// then offers Undo while the match stays on the watch.
@Observable
final class DeckViewModel {
    private enum Constants {
        /// Undo goes a little before the match leaves, so a last-moment tap still works.
        static let undoMargin: TimeInterval = 0.5
        /// The buttons come back ignoring taps this long, so a tap meant for
        /// Undo doesn't log another match.
        static let lockAfterConfirmation = Duration.milliseconds(700)
    }

    /// What the banner says after a match is logged.
    struct Logged: Equatable {
        let matchID: UUID
        let result: MatchResult
        /// The destination's record with the match in it.
        let record: WinLossRecord
    }

    let deckID: UUID
    var destination: WatchDestination
    var opponent: WatchArchetype?
    var wentFirst: Bool?
    private(set) var logged: Logged?
    private(set) var resultsAreLocked = false
    private let session: WatchSession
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

    /// Testing first, then casual. Tournaments come with their rounds, game by game.
    var destinations: [WatchDestination] {
        (session.current?.destinations(for: deckID) ?? [.casual]).filter { destination in
            if case .tournament = destination { false } else { true }
        }
    }

    func event(for destination: WatchDestination) -> WatchEvent? {
        session.current?.event(destination.eventID)
    }

    func title(for destination: WatchDestination) -> LocalizedStringResource {
        switch destination {
        case .casual: .deckCasualOption
        case .testing, .tournament: .deckTestingOption(event(for: destination)?.name ?? "")
        }
    }

    /// The session's record for testing; the deck's otherwise.
    var destinationRecord: WinLossRecord? {
        event(for: destination)?.record ?? deck?.record
    }

    /// The deck's record against the chosen opponent, when it has one.
    var matchup: WinLossRecord? {
        guard let opponent else { return nil }
        return deck?.matchups[opponent.id]
    }

    func log(_ result: MatchResult) {
        guard let deck else { return }
        let match = WatchLoggedMatch(
            id: UUID(),
            date: .now,
            deckID: deck.id,
            deckName: deck.name,
            destination: destination,
            games: [GameRecord(result, wentFirst: wentFirst)],
            result: result,
            opponent: opponent
        )
        session.log(match)
        logged = Logged(matchID: match.id, result: result, record: destinationRecord ?? WinLossRecord([result]))
        opponent = nil
        wentFirst = nil
        scheduleDismiss()
    }

    func undo() {
        guard let logged else { return }
        session.undo(logged.matchID)
        dismissTask?.cancel()
        self.logged = nil
        resultsAreLocked = false
    }

    /// The confirmation goes just before Undo can no longer stop the match leaving.
    private func scheduleDismiss() {
        dismissTask?.cancel()
        dismissTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(WatchOutbox.Constants.undoWindow - Constants.undoMargin))
            guard !Task.isCancelled, let self else { return }
            logged = nil
            resultsAreLocked = true
            try? await Task.sleep(for: Constants.lockAfterConfirmation)
            resultsAreLocked = false
        }
    }
}
