import Foundation
import Testing
@testable import Deckmaster

struct TableModeContextTests {
    private let id = UUID()

    @Test func theSidebarOpensItFromPlayADeckOrATournament() {
        #expect(TableModeContext(selection: .section(.play), path: []) == .play)
        #expect(TableModeContext(selection: .deck(id: id), path: []) == .deck(id))
        #expect(TableModeContext(selection: .tournament(id: id), path: []) == .tournament(id))
        #expect(TableModeContext(selection: .section(.collection), path: []) == nil)
        #expect(TableModeContext(selection: .section(.trainer), path: []) == nil)
    }

    @Test func thePageOnTopDecides() {
        #expect(TableModeContext(selection: .section(.play), path: [.testingSession(id: id)]) == .testingSession(id))
        #expect(TableModeContext(selection: .section(.decks), path: [.deck(id: id), .deckStats(deckID: id)]) == .deck(id))
        #expect(TableModeContext(selection: .deck(id: id), path: [.card(id: "sv10-1")]) == nil, "A card page isn't a place to log from")
    }
}
