import Foundation
import Testing
@testable import Deckmaster

struct TableModeContextTests {
    private let id = UUID()

    @Test func theSidebarOpensItFromPlayADeckOrATournament() {
        #expect(TableModeContext(selection: .allMatches, path: []) == .play)
        #expect(TableModeContext(selection: .deck(id: id), path: []) == .deck(id))
        #expect(TableModeContext(selection: .tournament(id: id), path: []) == .tournament(id))
        #expect(TableModeContext(selection: .allSets, path: []) == nil)
        #expect(TableModeContext(selection: nil, path: []) == nil)
    }

    @Test func thePageOnTopDecides() {
        #expect(TableModeContext(selection: .allMatches, path: [.testingSession(id: id)]) == .testingSession(id))
        #expect(TableModeContext(selection: .allDecks, path: [.deck(id: id), .deckStats(deckID: id)]) == .deck(id))
        #expect(TableModeContext(selection: .deck(id: id), path: [.card(id: "sv10-1")]) == nil, "A card page isn't a place to log from")
    }
}
