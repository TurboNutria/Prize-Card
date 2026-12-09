import Foundation
import PDFKit
import Testing
@testable import Deckmaster

struct ProxySheetViewModelTests {
    private let images = FakeImageCache()
    private let art = URL(string: "https://assets.tcgdex.net/en/sv/sv06/128")!

    @Test func printsTheMissingCopiesAtHighQuality() async throws {
        let viewModel = makeViewModel(cards: [card(count: 4, owned: 1, art: art), card(id: "energy", count: 9, owned: 0, art: nil)])

        await viewModel.load()

        #expect(images.requests.value == [TCGdexAssets.cardImage(art, quality: .high)])
        #expect(viewModel.copies.count == 12)
        #expect(viewModel.pageCount == 2)
        let pdf = try #require(viewModel.pdf)
        let document = try #require(PDFDocument(data: pdf))
        #expect(document.pageCount == 2)
        let page = try #require(document.page(at: 0))
        #expect(page.bounds(for: .mediaBox).size == PaperSize.a4.size)
    }

    @Test func choicesRedrawThePages() async throws {
        let viewModel = makeViewModel(cards: [card(count: 4, owned: 4, art: art), card(id: "candy", count: 1, owned: 0, art: art)])
        await viewModel.load()
        #expect(viewModel.pageCount == 1)

        viewModel.onlyMissing = false
        viewModel.paper = .letter
        await viewModel.rendered()

        #expect(viewModel.copies.count == 5)
        let pdf = try #require(viewModel.pdf)
        let document = try #require(PDFDocument(data: pdf))
        let page = try #require(document.page(at: 0))
        #expect(page.bounds(for: .mediaBox).size == PaperSize.letter.size)
    }

    @Test func onlyTheLastChoiceIsKept() async throws {
        let viewModel = makeViewModel(cards: [card(count: 4, owned: 0, art: art)])
        await viewModel.load()

        viewModel.paper = .letter
        #expect(viewModel.isRendering)
        viewModel.paper = .a4
        viewModel.paper = .letter
        await viewModel.rendered()

        #expect(!viewModel.isRendering)
        let pdf = try #require(viewModel.pdf)
        let page = try #require(PDFDocument(data: pdf)?.page(at: 0))
        #expect(page.bounds(for: .mediaBox).size == PaperSize.letter.size)
        #expect(try Data(contentsOf: try #require(viewModel.fileURL)) == pdf)
    }

    @Test func aCompleteDeckHasNothingMissingToPrint() async {
        let viewModel = makeViewModel(cards: [card(count: 4, owned: 4, art: art)])
        await viewModel.load()

        #expect(viewModel.state == .loaded)
        #expect(viewModel.pdf == nil)
        #expect(viewModel.fileURL == nil)
    }

    @Test func thePDFIsWrittenAsAFileNamedAfterTheDeck() async throws {
        let viewModel = makeViewModel(cards: [card(count: 1, owned: 0, art: art)])
        await viewModel.load()

        let url = try #require(viewModel.fileURL)
        #expect(url.pathExtension == "pdf")
        #expect(url.lastPathComponent.contains("Dragapult"))
        #expect(try Data(contentsOf: url) == viewModel.pdf)
    }

    @Test func severalDecksAreNamedByHowMany() async throws {
        let viewModel = makeViewModel(source: .decks(count: 3), cards: [card(count: 1, owned: 0, art: art)])
        await viewModel.load()

        let url = try #require(viewModel.fileURL)
        #expect(url.lastPathComponent.contains("3"))
    }

    @Test func aBinderIsNamedAfterIt() async throws {
        let viewModel = makeViewModel(source: .binder(name: "To print"), cards: [card(count: 1, owned: 0, art: art)])
        await viewModel.load()

        let url = try #require(viewModel.fileURL)
        #expect(url.lastPathComponent.contains("To print"))
    }

    private func makeViewModel(source: ProxySource = .deck(name: "Dragapult"), cards: [ProxyCard]) -> ProxySheetViewModel {
        ProxySheetViewModel(source: source, cards: cards, paper: .a4, loadCardImage: LoadCardImageUseCase(images: images))
    }

    private func card(id: String = "dreepy", count: Int, owned: Int, art: URL?) -> ProxyCard {
        ProxyCard(cardID: id, name: id, count: count, owned: owned, imageBaseURL: art)
    }
}
