import Foundation
import Testing
@testable import Deckmaster

struct WatchSnapshotPendingTests {
    private let deckID = UUID()
    private let sessionID = UUID()
    private let gardevoir = WatchArchetype(id: "gardevoir-ex", name: "Gardevoir ex")
    private let date = Date(timeIntervalSince1970: 1_800_000_000)

    private var snapshot: WatchSnapshot {
        WatchSnapshot(
            decks: [WatchDeck(id: deckID, name: "Zekrom", format: "standard", record: WinLossRecord(wins: 7, losses: 3), isFavorite: false, lastPlayedAt: nil, heroCardID: nil, matchups: [:])],
            events: [WatchEvent(id: sessionID, kind: .testing, name: "Lab", date: date, deckID: deckID, record: WinLossRecord(wins: 1), nextRound: nil)],
            recentOpponents: [WatchArchetype(id: "a", name: "A")]
        )
    }

    private func match(_ destination: WatchDestination, _ result: MatchResult, opponent: WatchArchetype? = nil) -> WatchLoggedMatch {
        WatchLoggedMatch(id: UUID(), date: date, deckID: deckID, deckName: "Zekrom", destination: destination, games: [GameRecord(result)], result: result, opponent: opponent)
    }

    @Test func aCasualMatchMovesTheDeckAndItsMatchup() {
        let counted = snapshot.counting([match(.casual, .loss, opponent: gardevoir)])

        #expect(counted.decks[0].record == WinLossRecord(wins: 7, losses: 4))
        #expect(counted.decks[0].matchups[gardevoir.id] == WinLossRecord(losses: 1))
        #expect(counted.decks[0].lastPlayedAt == date)
        #expect(counted.recentOpponents.map(\.id) == [gardevoir.id])
    }

    @Test func aTestingMatchMovesTheSessionButNotTheDeck() {
        let counted = snapshot.counting([match(.testing(sessionID), .win)])

        #expect(counted.decks[0].record == WinLossRecord(wins: 7, losses: 3))
        #expect(counted.events[0].record == WinLossRecord(wins: 2))
    }

    @Test func aMatchTheSnapshotAlreadyHasIsntCountedTwice() {
        let logged = match(.casual, .win)
        var listed = snapshot
        listed.recentMatchIDs = [logged.id]

        #expect(listed.counting([logged]).decks[0].record == WinLossRecord(wins: 7, losses: 3))
    }
}
