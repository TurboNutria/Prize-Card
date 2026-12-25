import Foundation
import SwiftData
import Testing
@testable import Deckmaster

struct CardPagerViewModelTests {
    private let context: ModelContext

    init() throws {
        context = ModelContext(try StoreFactory.makeContainer(at: .inMemory))
    }

    @Test func swipesThroughTheListInItsOrder() {
        let pager = makePager("b", siblings: ["c", "b", "a"])

        #expect(pager.cardIDs == ["c", "b", "a"])
        #expect(pager.currentID == "b")
        #expect(pager.settledID == "b")
    }

    @Test func aCardOpenedOnItsOwnHasNothingToSwipeTo() {
        #expect(makePager("a", siblings: []).cardIDs == ["a"])
        #expect(makePager("a", siblings: ["b", "c"]).cardIDs == ["a"], "A list without the card isn't its list")
    }

    @Test func aCardListedTwiceIsOnePage() {
        #expect(makePager("b", siblings: ["a", "b", "a"]).cardIDs == ["a", "b"])
    }

    @Test func settlesOnlyWhenTheSwipeEnds() {
        let pager = makePager("a", siblings: ["a", "b"])

        pager.currentID = "b"
        #expect(pager.settledID == "a")
        pager.settle()

        #expect(pager.settledID == "b")
    }

    @Test(arguments: [
        (pages: 0.05, velocity: 900.0, target: 2, "A short flick is enough"),
        (pages: 1.8, velocity: 5000.0, target: 2, "A hard one still moves a single card"),
        (pages: -0.05, velocity: -900.0, target: 0, "Back"),
        (pages: 0.6, velocity: -900.0, target: 1, "Flicked back before lifting"),
        (pages: 0.3, velocity: 0.0, target: 1, "Let go before halfway"),
        (pages: 0.7, velocity: 0.0, target: 2, "Let go past halfway"),
    ])
    func aSwipeMovesOneCardAtMost(pages: Double, velocity: Double, target: Int, reason: String) {
        let pager = makePager("b", siblings: ["a", "b", "c", "d"])

        #expect(pager.swipeTarget(from: 1, pages: pages, velocity: velocity) == target, Comment(rawValue: reason))
    }

    @Test func aSwipeStopsAtTheEnds() {
        let pager = makePager("a", siblings: ["a", "b"])

        #expect(pager.swipeTarget(from: 0, pages: -0.5, velocity: -900) == 0)
        #expect(pager.swipeTarget(from: 1, pages: 0.5, velocity: 900) == 1)
    }

    @Test func arrowKeysMoveOneCardAPress() {
        let pager = makePager("a", siblings: ["a", "b", "c", "d"])

        pager.step(by: 1)
        #expect(pager.steppingIndex == 1)
        #expect(pager.currentID == "a", "The card changes as the page slides in")
        pager.step(by: 1)
        #expect(pager.steppingIndex == 2, "A press before the first arrives adds to it")
        pager.settle()

        #expect(pager.currentID == "c")
        #expect(pager.settledID == "c")
        #expect(pager.steppingIndex == nil)
    }

    @Test func arrowKeysStopAtTheEnds() {
        let pager = makePager("a", siblings: ["a", "b"])

        pager.step(by: -1)
        #expect(pager.steppingIndex == nil)
        pager.step(by: 1)
        pager.step(by: 1)
        #expect(pager.steppingIndex == 1)
    }

    @Test func aSwipeTakesOverFromTheArrowKeys() {
        let pager = makePager("a", siblings: ["a", "b", "c"])

        pager.step(by: 2)
        pager.cancelStepping()
        pager.currentID = "b"
        pager.settle()

        #expect(pager.currentID == "b")
    }

    @Test func aCardKeepsItsPage() {
        let pager = makePager("a", siblings: ["a", "b"])

        #expect(pager.page(for: "b") === pager.page(for: "b"))
        #expect(pager.page(for: "b").cardID == "b")
    }

    private func makePager(_ cardID: String, siblings: [String]) -> CardPagerViewModel {
        let collection = SwiftDataCollectionRepository(context: context)
        let binders = SwiftDataBinderRepository(context: context)
        return CardPagerViewModel(cardID: cardID, siblings: siblings) {
            CardDetailViewModel(
                cardID: $0,
                loadCardDetails: LoadCardDetailsUseCase(cardDetails: FakeCardDetailsLoader()),
                setCardQuantity: SetCardQuantityUseCase(collection: collection),
                setCardFeatured: SetCardFeaturedUseCase(collection: collection),
                createBinder: CreateBinderUseCase(binders: binders),
                addCardsToBinder: AddCardsToBinderUseCase(binders: binders)
            )
        }
    }
}
