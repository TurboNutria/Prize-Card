import Foundation
import Testing
@testable import Deckmaster

struct WatchPayloadTests {
    private let match = WatchLoggedMatch(
        id: UUID(),
        date: Date(timeIntervalSince1970: 1_800_000_000),
        deckID: UUID(),
        deckName: "Zekrom",
        destination: .tournament(UUID()),
        games: [GameRecord(.win, wentFirst: true), GameRecord(.loss, wentFirst: false), GameRecord(.win)],
        result: .win,
        opponent: WatchArchetype(id: "gardevoir-ex", name: "Gardevoir ex")
    )

    @Test func aMatchRoundTrips() throws {
        let data = try WatchPayload.encode(match)

        #expect(WatchPayload.decode(WatchLoggedMatch.self, from: data) == match)
    }

    @Test func theSameSnapshotGivesTheSameBytes() throws {
        let snapshot = WatchSnapshot(popularArchetypes: [
            "standard": [WatchArchetype(id: "a", name: "A")],
            "expanded": [WatchArchetype(id: "b", name: "B")],
        ])

        #expect(try WatchPayload.encode(snapshot) == WatchPayload.encode(snapshot))
    }

    @Test func aNewerFormatIsIgnored() throws {
        var newer = match
        newer.formatVersion = WatchPayload.formatVersion + 1

        #expect(WatchPayload.decode(WatchLoggedMatch.self, from: try WatchPayload.encode(newer)) == nil)
        #expect(WatchPayload.decode(WatchLoggedMatch.self, from: Data("not json".utf8)) == nil)
    }
}
