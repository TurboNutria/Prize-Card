import Foundation
import PDFKit
import Testing
@testable import Deckmaster

struct DeckPDFTests {
    @Test func requiresPlayerDetailsAndAtLeastOneCard() {
        let model = DeckPDFViewModel(deckName: "Deck", list: PTCGLCodec.decode("4 Iono").list, playerID: nil)
        #expect(!model.canPreview)
        model.playerID = "001-234 56"
        #expect(!model.canPreview)
        model.fullName = "Alex Pérez García"
        for year in ["99", "198x", "0000", "9999", "20001"] {
            model.birthYear = year
            #expect(!model.canPreview)
        }
        model.birthYear = "2001"
        #expect(model.canPreview)
        model.fullName = "   "
        model.makePreview()
        #expect(!model.canPreview)
        #expect(model.preview == nil)
        model.fullName = "Alex Pérez García"
        for id in ["", "---", "123ABC", "12٣", "  "] {
            model.playerID = id
            #expect(!model.canPreview)
        }

        let empty = DeckPDFViewModel(deckName: "Deck", list: DeckList(), playerID: "123456")
        empty.fullName = "Alex Pérez García"
        empty.birthYear = "2001"
        empty.makePreview()
        #expect(!empty.canPreview)
        #expect(empty.preview == nil)
    }

    @Test func exportsTheEditedIDAndEveryLineAsText() throws {
        let text = try Fixture.text("limitless-dragapult-ex")
        let model = DeckPDFViewModel(deckName: "Dragapult / ex", list: PTCGLCodec.decode(text).list, playerID: "9876543")
        #expect(model.playerID == "9876543")
        #expect(model.fullName.isEmpty)
        model.fullName = "  Alex Pérez  García  "
        model.playerID = "001-234 56"
        model.birthYear = "2001"
        model.makePreview()

        let file = try #require(model.preview)
        #expect(file.filename == "Dragapult - ex - Decklist.pdf")
        let document = try #require(PDFDocument(data: file.data))
        #expect(document.pageCount == 1)
        let contents = try #require(document.string)
        #expect(contents.contains("Dragapult / ex"))
        #expect(contents.contains("Alex Pérez García"))
        #expect(contents.contains("00123456"))
        #expect(!contents.contains("9876543"))
        #expect(contents.contains("2001"))
        for line in text.split(whereSeparator: \.isNewline) {
            #expect(contents.contains(line))
        }
    }

    @Test(arguments: PaperSize.allCases)
    func fitsSixtyDistinctCardsAndPaginatesOversizedLists(paper: PaperSize) throws {
        for count in [60, 110] {
            let cards = (1...count).map { "1 Pokémon number \($0) TWM \($0)" }
            let text = (["Pokémon: \(count)"] + cards + ["Total Cards: \(count)"]).joined(separator: "\n")
            let data = try #require(DeckPDFRenderer.render(
                deckName: "Pokémon", listText: text, playerName: "Alex Pérez García",
                playerID: "123456", birthYear: "1998", paper: paper
            ))
            let document = try #require(PDFDocument(data: data))
            #expect(document.pageCount == (count == 60 ? 1 : 2))
            let contents = try #require(document.string)
            for card in cards {
                #expect(contents.contains(card))
            }
            #expect(contents.contains("Total Cards: \(count)"))
            for index in 0..<document.pageCount {
                let page = try #require(document.page(at: index))
                #expect(page.bounds(for: .mediaBox).size == paper.size)
                #expect(page.string?.contains("Alex Pérez García") == true)
                #expect(page.string?.contains("123456") == true)
            }
        }
    }
}
