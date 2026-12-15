import Foundation
import Testing
@testable import Deckmaster

struct NavigationModelTests {
    private let id = UUID()

    @Test func tappingTheShownItemGoesBackToItsFirstPage() {
        let navigation = NavigationModel()
        navigation.show(.section(.collection), then: [.set(id: "sv06"), .card(id: "sv06-128")])

        navigation.select(.section(.collection))

        #expect(navigation.selection == .section(.collection))
        #expect(navigation.path.isEmpty)
    }

    @Test func eachItemKeepsItsOwnPages() {
        let navigation = NavigationModel()
        navigation.show(.section(.collection), then: [.set(id: "sv06")])

        navigation.select(.section(.decks))
        #expect(navigation.path.isEmpty)
        navigation.select(.section(.collection))

        #expect(navigation.path == [.set(id: "sv06")])
    }

    @Test func regularWidthOpensAnItemInTheSidebar() {
        let navigation = NavigationModel()

        navigation.show(.deck(id: id), then: [.deckStats(deckID: id)])

        #expect(navigation.selection == .deck(id: id))
        #expect(navigation.path == [.deckStats(deckID: id)])
    }

    @Test func compactWidthOpensAnItemOnItsSectionsTab() {
        let navigation = NavigationModel()
        navigation.setCompact(true)

        navigation.show(.deck(id: id), then: [.deckStats(deckID: id)])

        #expect(navigation.selection == .section(.decks))
        #expect(navigation.path == [.deck(id: id), .deckStats(deckID: id)])
    }

    @Test func goingCompactMovesTheOpenItemOntoItsTab() {
        let navigation = NavigationModel()
        navigation.show(.binder(id: id), then: [.card(id: "sv10-1")])

        navigation.setCompact(true)

        #expect(navigation.selection == .section(.collection))
        #expect(navigation.path == [.binder(id: id), .card(id: "sv10-1")])
    }

    @Test func goingCompactLeavesASectionAsItIs() {
        let navigation = NavigationModel()
        navigation.show(.section(.play), then: [.tournament(id: id)])

        navigation.setCompact(true)

        #expect(navigation.selection == .section(.play))
        #expect(navigation.path == [.tournament(id: id)])
    }

    @Test func searchingCardsOpensSearch() {
        let navigation = NavigationModel()

        navigation.searchCards()

        #expect(navigation.selection == .section(.search))
        #expect(navigation.searchRequests == 1)
    }

    @Test func scanningCardsOpensCollectionAndAsksForTheScanner() {
        let navigation = NavigationModel()
        navigation.show(.section(.play))

        navigation.scanCards()

        #expect(navigation.selection == .section(.collection))
        #expect(navigation.isScanRequested)
    }
}
