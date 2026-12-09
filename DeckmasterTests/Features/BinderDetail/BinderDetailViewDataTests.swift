import Foundation
import SwiftData
import Testing
@testable import Deckmaster

struct BinderDetailViewDataTests {
    private let context: ModelContext
    private let binder: Binder
    private let catalog: [CatalogCard]
    private let sets: [CatalogSet]

    init() throws {
        context = ModelContext(try StoreFactory.makeContainer(at: .inMemory))
        let repository = SwiftDataBinderRepository(context: context)
        let binderID = try repository.createBinder(name: "Favourites")
        let rows: [(id: String, setID: String, name: String, category: CardCategory?)] = [
            ("sv06-128", "sv06", "Dreepy", .pokemon),
            ("sve-5", "sve", "Basic Psychic Energy", .energy),
            ("sv02-185", "sv02", "Iono", .trainer),
            ("sv01-166", "sv01", "Arven", .trainer),
            ("sv01-1", "sv01", "Pineco", nil),
            ("sv06-172", "sv06", "Boss's Orders", .trainer),
        ]
        try repository.add(rows.map { CollectibleCard(cardID: $0.id, setID: $0.setID, name: $0.name, functionalKey: nil) }, toBinder: binderID)
        catalog = rows.map { row in
            let card = CatalogCard(cardID: row.id, setID: row.setID, localID: "", name: row.name, sortIndex: 0)
            card.categoryRaw = row.category?.rawValue
            return card
        }
        sets = [("sv01", 0.0), ("sv02", 100.0), ("sv06", 400.0), ("sve", 500.0)].map { setID, days in
            let set = CatalogSet(setID: setID, name: setID)
            set.releaseDate = Date(timeIntervalSince1970: days * 86_400)
            return set
        }
        binder = try #require(try context.fetch(FetchDescriptor<Binder>(predicate: #Predicate { $0.uuid == binderID })).first)
    }

    @Test func customOrderIsTheBinders() {
        #expect(ids(.custom) == ["sv06-128", "sve-5", "sv02-185", "sv01-166", "sv01-1", "sv06-172"])
    }

    @Test func sortingPutsPokemonThenTrainersThenEnergyThenUnknown() {
        #expect(ids(.name) == ["sv06-128", "sv01-166", "sv06-172", "sv02-185", "sve-5", "sv01-1"])
        #expect(ids(.set) == ["sv06-128", "sv01-166", "sv02-185", "sv06-172", "sve-5", "sv01-1"])
    }

    @Test func oneProxyPerCardAndOnlyTheExactPrintingIsOwned() {
        let dreepy = OwnedCard(cardID: "sv06-128", variant: .normal, quantity: 3)
        // Another printing of Iono: the binder still shows its Iono greyed out.
        let reprint = OwnedCard(cardID: "sv04-237", variant: .normal, quantity: 4)
        reprint.functionalKey = FunctionalKey.trainer(name: "Iono").rawValue

        let cards = BinderDetailViewData(binder: binder, catalog: catalog, owned: [dreepy, reprint], sets: sets).proxyCards

        #expect(cards.map(\.count) == Array(repeating: 1, count: 6))
        #expect(ProxyPrintList.copies(of: cards, onlyMissing: true).map(\.cardID) == ["sve-5", "sv02-185", "sv01-166", "sv01-1", "sv06-172"])
    }

    private func ids(_ sort: CardSortOrder) -> [String] {
        BinderDetailViewData(binder: binder, catalog: catalog, owned: [], sets: sets, sort: sort).items.map(\.id)
    }
}
