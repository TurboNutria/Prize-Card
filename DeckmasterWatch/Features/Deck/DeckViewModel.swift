import Foundation
import Observation

/// One tap logs a match with the chosen destination, opponent and turn,
/// then offers Undo while the match stays on the watch.
@Observable
final class DeckViewModel {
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
        logged = Logged(matchID: match.id, result: result, record: currentRecord ?? WinLossRecord([result]))
        opponent = nil
        wentFirst = nil
        scheduleDismiss()
    }

    func undo() {
        guard let logged else { return }
        session.undo(logged.matchID)
        dismissTask?.cancel()
        self.logged = nil
    }

    /// Testing goes to the session's record; the rest to the deck's.
    private var currentRecord: WinLossRecord? {
        event(for: destination)?.record ?? deck?.record
    }

    /// The banner goes when Undo can no longer stop the match leaving.
    private func scheduleDismiss() {
        dismissTask?.cancel()
        dismissTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(WatchOutbox.Constants.undoWindow))
            guard !Task.isCancelled else { return }
            self?.logged = nil
        }
    }
}
