import Foundation
import SwiftData
import Testing
@testable import Deckmaster

struct DeckDetailViewDataTests {
    private let context: ModelContext
    private let now = Date(timeIntervalSince1970: 1_800_000_000)

    init() throws {
        context = ModelContext(try StoreFactory.makeContainer(at: .inMemory))
    }

    @Test func cardsAreGroupedBySectionInListOrder() {
        let cards = [
            deckCard("sve-005", "Psychic Energy", 8, position: 0, section: .energy),
            deckCard("sv02-185", "Iono", 4, position: 1, section: .trainer),
            deckCard("sv06-128", "Dreepy", 4, position: 2, section: .pokemon),
            deckCard("sv06-130", "Dragapult ex", 2, position: 3, section: .pokemon),
            deckCard("old-1", "Mystery", 1, position: 4, section: nil),
        ]

        let data = make(cards: cards)

        #expect(data.sections.map(\.category) == [.pokemon, .trainer, .energy, nil])
        #expect(data.sections[0].cells.map(\.id) == ["sv06-128", "sv06-130"])
        #expect(data.sections[0].cardCount == 6)
        #expect(data.cardCount == 19)
    }

    @Test func theCatalogCategoryWinsOverTheListSection() {
        let iono = catalogCard("sv02-185", "Iono", category: .trainer)

        let data = make(cards: [deckCard("sv02-185", "Iono", 4, position: 0, section: .pokemon)], catalog: [iono])

        #expect(data.sections.map(\.category) == [.trainer])
    }

    @Test func reprintsCountAsOwned() {
        let key = FunctionalKey.trainer(name: "Iono")
        let iono = catalogCard("sv02-185", "Iono", category: .trainer)
        iono.functionalKey = key.rawValue
        let reprint = OwnedCard(cardID: "sv04.5-080", variant: .normal, quantity: 3)
        reprint.functionalKey = key.rawValue
        context.insert(reprint)
        let row = deckCard("sv02-185", "Iono", 4, position: 0, section: .trainer)
        row.functionalKey = key.rawValue

        let data = make(cards: [row], catalog: [iono], owned: [reprint])

        let cell = data.sections[0].cells[0]
        #expect(cell.owned == 3)
        #expect(!cell.isComplete)
        #expect(data.missingCount == 1)
    }

    @Test func rulesUseTheCatalogDetails() {
        let catcher = catalogCard("sv05-157", "Prime Catcher", category: .trainer)
        catcher.isStandardLegal = false
        catcher.regulationMark = "H"

        let data = make(cards: [deckCard("sv05-157", "Prime Catcher", 1, position: 0, section: .trainer)], catalog: [catcher])

        #expect(data.validation.notLegalCardIDs == ["sv05-157"])
        #expect(data.validation.issues.contains(.notLegal(copies: 1, format: .standard)))
        #expect(data.sections[0].cells[0].isNotLegal)
    }

    @Test func theExportUsesPTCGLCodesAndNumbers() {
        let set = CatalogSet(setID: "sv06", name: "Twilight Masquerade")
        set.ptcglCode = "TWM"
        context.insert(set)
        let dreepy = CatalogCard(cardID: "sv06-128", setID: "sv06", localID: "128", name: "Dreepy", sortIndex: 0)
        dreepy.categoryRaw = CardCategory.pokemon.rawValue
        context.insert(dreepy)
        let cards = [
            deckCard("sv06-128", "Dreepy", 4, position: 0, section: .pokemon),
            deckCard("gone-1", "Mystery", 1, position: 1, section: .trainer),
        ]

        let data = DeckDetailViewData(cards: cards, catalog: [dreepy], sets: [set], owned: [], format: .standard, now: now)

        #expect(PTCGLCodec.encode(data.exportList) == "Pokémon: 4\n4 Dreepy TWM 128\n\nTrainer: 1\n1 Mystery\n\nTotal Cards: 5\n")
    }

    @Test func sortingOrdersTheCardsInsideEachSection() {
        let cards = [
            deckCard("sv06-130", "Dragapult ex", 2, position: 0, section: .pokemon),
            deckCard("sv02-185", "Iono", 4, position: 1, section: .trainer),
            deckCard("sv01-166", "Arven", 4, position: 2, section: .trainer),
            deckCard("sv06-128", "Dreepy", 4, position: 3, section: .pokemon),
        ]

        let byName = make(cards: cards, sort: .name)
        #expect(byName.sections.map(\.category) == [.pokemon, .trainer])
        #expect(byName.sections.map { $0.cells.map(\.name) } == [["Dragapult ex", "Dreepy"], ["Arven", "Iono"]])

        let bySet = make(cards: cards, sort: .set)
        #expect(bySet.sections.map { $0.cells.map(\.id) } == [["sv06-128", "sv06-130"], ["sv01-166", "sv02-185"]])

        let asListed = make(cards: cards)
        #expect(asListed.sections.map { $0.cells.map(\.id) } == [["sv06-130", "sv06-128"], ["sv02-185", "sv01-166"]])
    }

    private func make(cards: [DeckCard], catalog: [CatalogCard] = [], owned: [OwnedCard] = [], sort: CardSortOrder = .custom) -> DeckDetailViewData {
        DeckDetailViewData(cards: cards, catalog: catalog, sets: [], owned: owned, format: .standard, now: now, sort: sort)
    }

    private func deckCard(_ id: String, _ name: String, _ count: Int, position: Int, section: CardCategory?) -> DeckCard {
        let row = DeckCard(cardID: id, name: name, count: count, position: position)
        row.section = section
        context.insert(row)
        return row
    }

    private func catalogCard(_ id: String, _ name: String, category: CardCategory) -> CatalogCard {
        let card = CatalogCard(cardID: id, setID: "set", localID: "1", name: name, sortIndex: 0)
        card.categoryRaw = category.rawValue
        context.insert(card)
        return card
    }
}
