import Foundation
import SwiftData
import Testing
@testable import Deckmaster

struct AllCardsViewDataTests {
    private let context: ModelContext
    private let owned: [OwnedCard]
    private let catalog: [CatalogCard]
    private let sets: [CatalogSet]

    init() throws {
        context = ModelContext(try StoreFactory.makeContainer(at: .inMemory))
        let rows: [(id: String, setID: String, name: String, sortIndex: Int, category: CardCategory?)] = [
            ("sv06-128", "sv06", "Dreepy", 128, .pokemon),
            ("sv06-172", "sv06", "Boss's Orders", 172, .trainer),
            ("sv06-20", "sv06", "Pecharunt", 20, .pokemon),
            ("sv02-185", "sv02", "Iono", 185, .trainer),
            ("sve-5", "sve", "Basic Psychic Energy", 5, .energy),
            ("sv01-1", "sv01", "Pineco", 1, nil),
        ]
        catalog = rows.map { row in
            let card = CatalogCard(cardID: row.id, setID: row.setID, localID: "", name: row.name, sortIndex: row.sortIndex)
            card.categoryRaw = row.category?.rawValue
            return card
        }
        let copies: [(id: String, variant: CardVariant, quantity: Int)] = [
            ("sv06-128", .normal, 2),
            ("sv06-128", .reverse, 1),
            ("sv06-172", .normal, 4),
            ("sv06-20", .normal, 1),
            ("sv02-185", .normal, 3),
            ("sve-5", .normal, 10),
            ("sv01-1", .normal, 1),
            ("sv02-1", .normal, 0),
        ]
        owned = copies.map { copy in
            let card = OwnedCard(cardID: copy.id, variant: copy.variant, quantity: copy.quantity)
            card.setID = String(copy.id.prefix { $0 != "-" })
            card.name = copy.id
            return card
        }
        sets = [("sv01", 0.0), ("sv02", 100.0), ("sv06", 400.0), ("sve", 500.0)].map { setID, days in
            let set = CatalogSet(setID: setID, name: setID.uppercased())
            set.releaseDate = Date(timeIntervalSince1970: days * 86_400)
            return set
        }
    }

    @Test func bySetIsNewestSetFirstInCollectorOrder() {
        let data = AllCardsViewData(owned: owned, catalog: catalog, sets: sets, sort: .set)
        #expect(data.sections.map(\.id) == ["set.sve", "set.sv06", "set.sv02", "set.sv01"])
        #expect(data.sections[1].items.map(\.id) == ["sv06-20", "sv06-128", "sv06-172"])
        #expect(data.sections[1].heading == .set(id: "sv06", name: "SV06", symbolURL: nil))
    }

    @Test func byNameGroupsPokemonTrainersEnergyThenUnknown() {
        let data = AllCardsViewData(owned: owned, catalog: catalog, sets: sets, sort: .name)
        #expect(data.sections.map(\.heading) == [.category(.pokemon), .category(.trainer), .category(.energy), .category(nil)])
        #expect(data.sections.map { $0.items.map(\.id) } == [["sv06-128", "sv06-20"], ["sv06-172", "sv02-185"], ["sve-5"], ["sv01-1"]])
    }

    @Test func copiesOfACardShareOneCellAndUnownedRowsAreLeftOut() {
        let data = AllCardsViewData(owned: owned, catalog: catalog, sets: sets, sort: .set)
        let items = data.sections.flatMap(\.items)
        #expect(data.cardCount == 6)
        #expect(items.first { $0.id == "sv06-128" }?.quantity == 3)
        #expect(!items.contains { $0.id == "sv02-1" })
    }

    @Test func cardsMissingFromTheCatalogUseTheCollectionsName() {
        let data = AllCardsViewData(owned: owned, catalog: [], sets: [], sort: .name)
        #expect(data.sections.map(\.heading) == [.category(nil)])
        #expect(data.sections[0].items.first { $0.id == "sv02-185" }?.name == "sv02-185")
    }
}
