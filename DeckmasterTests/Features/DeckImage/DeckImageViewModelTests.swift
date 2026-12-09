import Foundation
import SwiftUI
import Testing
import UIKit
@testable import Deckmaster

struct DeckImageViewModelTests {
    private let images = FakeImageCache()
    private let hero = URL(string: "https://assets.tcgdex.net/en/sv/sv06/130")!
    private let dreepy = URL(string: "https://assets.tcgdex.net/en/sv/sv06/128")!

    @Test func contentTakesTheDeckPageSectionsAndCountsTheCards() {
        let content = content()

        #expect(content.cardCount == 7)
        #expect(content.sections.map(\.cardCount) == [6, 1])
        #expect(content.sections.last?.cards.first?.imageBaseURL == nil)
        #expect(content.imageBaseURLs == [hero, dreepy], "The hero first, once, and cards without art left out")
    }

    @Test func loadsTheHeroLargeAndTheCardsSmall() async {
        let viewModel = DeckImageViewModel(content: content(), loadCardImage: LoadCardImageUseCase(images: images))

        await viewModel.load()

        #expect(viewModel.state == .loaded)
        #expect(Set(images.requests.value) == [
            TCGdexAssets.cardImage(hero, quality: .high),
            TCGdexAssets.cardImage(dreepy, quality: .low),
        ])
        #expect(viewModel.images.keys.sorted { $0.absoluteString < $1.absoluteString } == [dreepy, hero])
    }

    @Test func artThatCantLoadIsLeftForTheNameTile() async {
        images.failing.value = [TCGdexAssets.cardImage(dreepy, quality: .low)]
        let viewModel = DeckImageViewModel(content: content(), loadCardImage: LoadCardImageUseCase(images: images))

        await viewModel.load()

        #expect(viewModel.state == .loaded)
        #expect(viewModel.images[dreepy] == nil)
        #expect(viewModel.images[hero] != nil)
    }

    @Test func rendersTwelveHundredPixelsWideAndTheRecordChangesIt() async throws {
        let viewModel = DeckImageViewModel(content: content(), loadCardImage: LoadCardImageUseCase(images: images))
        await viewModel.load()

        let plain = try #require(render(viewModel))
        viewModel.includesRecord = true
        let withRecord = try #require(render(viewModel))

        #expect(plain.size.width * plain.scale == 1200)
        // The hero card is taller than the text beside it, so the size stays; the pixels don't.
        #expect(withRecord.pngData() != plain.pngData())
    }

    private func render(_ viewModel: DeckImageViewModel) -> PlatformImage? {
        DeckImageRenderer.render(
            content: viewModel.content,
            images: viewModel.images,
            includesRecord: viewModel.includesRecord,
            includesList: viewModel.includesList,
            theme: .classic,
            colorScheme: .dark
        )
    }

    private func content() -> DeckImageContent {
        DeckImageContent(
            name: "Dragapult",
            format: .standard,
            archetypeName: "Dragapult",
            record: WinLossRecord(wins: 7, losses: 3),
            heroImageBaseURL: hero,
            sections: [
                DeckDetailViewData.Section(category: .pokemon, cells: [
                    DeckDetailViewData.Cell(id: "sv06-128", name: "Dreepy", count: 4, owned: 0, imageBaseURL: dreepy, isNotLegal: false),
                    DeckDetailViewData.Cell(id: "sv06-130", name: "Dragapult ex", count: 2, owned: 0, imageBaseURL: hero, isNotLegal: false),
                ]),
                DeckDetailViewData.Section(category: .energy, cells: [
                    DeckDetailViewData.Cell(id: "sve-5", name: "Psychic Energy", count: 1, owned: 0, imageBaseURL: nil, isNotLegal: false),
                ]),
            ]
        )
    }
}
