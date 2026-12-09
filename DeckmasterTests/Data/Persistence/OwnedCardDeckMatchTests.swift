import Foundation
import SwiftData
import Testing
@testable import Deckmaster

struct OwnedCardDeckMatchTests {
    private let context: ModelContext

    init() throws {
        context = ModelContext(try StoreFactory.makeContainer(at: .inMemory))
    }

    @Test func theStoreFindsCopiesByPrintingReprintOrName() throws {
        let iono = DeckCard(cardID: "sv02-185", name: "Iono", count: 4, position: 0)
        iono.functionalKey = "trainer:iono"
        let dreepy = DeckCard(cardID: "sv06-128", name: "Dreepy", count: 4, position: 1)
        owned("sv02-185", name: "Iono", key: "trainer:iono")
        owned("sv04pt5-080", name: "Iono", key: "trainer:iono")
        owned("sv06-128", name: "Dreepy", key: nil)
        owned("tw-dreepy", name: "Dreepy", key: nil)
        owned("sv01-196", name: "Arven", key: "trainer:arven")
        owned("sv01-001", name: "Pineco", key: nil)

        let found = try context.fetch(FetchDescriptor(predicate: OwnedCard.matching([iono, dreepy])))

        #expect(Set(found.map(\.cardID)) == ["sv02-185", "sv04pt5-080", "sv06-128", "tw-dreepy"])
    }

    @Test func aDeckWithNoKeysYetDoesNotMatchCardsWithoutOne() throws {
        let dreepy = DeckCard(cardID: "sv06-128", name: "Dreepy", count: 4, position: 0)
        owned("sv01-001", name: "Pineco", key: nil)

        let found = try context.fetch(FetchDescriptor(predicate: OwnedCard.matching([dreepy])))

        #expect(found.isEmpty)
    }

    private func owned(_ cardID: String, name: String, key: String?) {
        let card = OwnedCard(cardID: cardID, variant: .normal, quantity: 1)
        card.name = name
        card.functionalKey = key
        context.insert(card)
    }
}
