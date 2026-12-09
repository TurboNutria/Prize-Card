import Foundation
import Testing
@testable import Deckmaster

struct WatchSnapshotChoicesTests {
    private let deckID = UUID()

    private func event(_ kind: WatchEventKind) -> WatchEvent {
        WatchEvent(id: UUID(), kind: kind, name: "Event", date: .now, deckID: deckID, record: WinLossRecord(), nextRound: kind == .tournament ? 1 : nil)
    }

    @Test func testingComesFirstThenTheTournamentThenCasual() {
        let tournament = event(.tournament)
        let testing = event(.testing)
        let snapshot = WatchSnapshot(events: [tournament, testing])

        #expect(snapshot.destinations(for: deckID) == [.testing(testing.id), .tournament(tournament.id), .casual])
        #expect(snapshot.destinations(for: UUID()) == [.casual])
    }

    @Test func eachOpponentIsOfferedOnce() {
        let recent = WatchArchetype(id: "gardevoir-ex", name: "Gardevoir ex")
        let custom = WatchArchetype(id: "custom-1", name: "Mine")
        let deck = WatchDeck(id: deckID, name: "Zekrom", format: "standard", record: WinLossRecord(), isFavorite: false, lastPlayedAt: nil, heroCardID: nil, matchups: [:])
        let snapshot = WatchSnapshot(
            recentOpponents: [recent],
            customArchetypes: [custom],
            popularArchetypes: ["standard": [recent, WatchArchetype(id: "dragapult-ex", name: "Dragapult ex")], "expanded": [WatchArchetype(id: "x", name: "X")]]
        )

        let choices = snapshot.opponentChoices(for: deck)

        #expect(choices.recent == [recent])
        #expect(choices.others.map(\.id) == ["custom-1", "dragapult-ex"])
    }
}
