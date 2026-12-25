import Testing
@testable import Deckmaster

struct BinderPagesTests {
    @Test func cardsFillNinePocketsAPageInOrder() {
        let pages = BinderPages.pages(of: Array(1...10))

        #expect(pages.count == 2)
        #expect(pages[0] == (1...9).map(Optional.some))
        #expect(pages[1] == [10] + Array(repeating: nil, count: 8))
    }

    @Test func theLastSpreadIsAlwaysWhole() {
        let pages = BinderPages.pages(of: Array(1...19))

        #expect(pages.count == 4, "19 cards need three pages, so a blank fourth closes the spread")
        #expect(pages[3] == Array(repeating: nil, count: 9))
    }

    @Test func anEmptyBinderStillOpensOnASpread() {
        #expect(BinderPages.pages(of: [Int]()) == Array(repeating: Array(repeating: nil, count: 9), count: 2))
    }

    @Test func fullSpreadsGetNoBlankPage() {
        #expect(BinderPages.pages(of: Array(1...18)).count == 2)
    }

    @Test func aSpreadHoldsEighteenCards() {
        #expect(BinderPages.spread(ofCardAt: 0) == 0)
        #expect(BinderPages.spread(ofCardAt: 17) == 0)
        #expect(BinderPages.spread(ofCardAt: 18) == 1)
    }
}
