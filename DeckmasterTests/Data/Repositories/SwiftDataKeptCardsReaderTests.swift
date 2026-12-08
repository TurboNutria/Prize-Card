import Foundation
import SwiftData
import Testing
@testable import Deckmaster

struct SwiftDataKeptCardsReaderTests {
    private let context: ModelContext
    private let reader: SwiftDataKeptCardsReader

    init() throws {
        let container = try StoreFactory.makeContainer(at: .inMemory)
        context = ModelContext(container)
        reader = SwiftDataKeptCardsReader(modelContainer: container)
    }

    @Test func keepsOwnedBinderAndDeckCardsAtLowQuality() async throws {
        for id in ["owned", "sold", "inBinder", "inDeck", "elsewhere"] { insertCatalogCard(id) }
        context.insert(OwnedCard(cardID: "owned", variant: .normal, quantity: 2))
        context.insert(OwnedCard(cardID: "sold", variant: .normal, quantity: 0))
        let binder = Binder(name: "Favourites", sortOrder: 0)
        context.insert(binder)
        binder.cards = [BinderCard(cardID: "inBinder", name: "", setID: "", position: 0)]
        let deck = Deck(name: "Dragapult", format: .standard)
        context.insert(deck)
        let version = DeckVersion(number: 1)
        deck.versions = [version]
        version.cards = [DeckCard(cardID: "inDeck", name: "", count: 4, position: 0)]
        try context.save()

        let art = try await reader.keptCardArt()

        #expect(art.lowQuality == Set(["owned", "inBinder", "inDeck"].map(baseURL)))
        #expect(art.highQuality.isEmpty)
    }

    @Test func keepsCardsThatStandForSomethingAtBothQualities() async throws {
        for id in ["hero", "backdrop", "avatar", "icon"] { insertCatalogCard(id) }
        let deck = Deck(name: "Dragapult", format: .standard)
        deck.heroCardID = "hero"
        deck.backgroundCardID = "backdrop"
        context.insert(deck)
        let profile = TrainerProfile(name: "Red")
        profile.avatarCardID = "avatar"
        context.insert(profile)
        let archetype = CustomArchetype(name: "Rogue")
        archetype.iconCardID = "icon"
        context.insert(archetype)
        try context.save()

        let art = try await reader.keptCardArt()

        let expected = Set(["hero", "backdrop", "avatar", "icon"].map(baseURL))
        #expect(art.highQuality == expected)
        #expect(art.lowQuality == expected)
    }

    @Test func cardsWithoutArtAreLeftOut() async throws {
        let energy = CatalogCard(cardID: "energy", setID: "sv", localID: "1", name: "Basic Fire Energy", sortIndex: 0)
        context.insert(energy)
        context.insert(OwnedCard(cardID: "energy", variant: .normal, quantity: 10))
        try context.save()

        #expect(try await reader.keptCardArt().lowQuality.isEmpty)
    }

    private func insertCatalogCard(_ id: String) {
        let card = CatalogCard(cardID: id, setID: "sv", localID: id, name: id, sortIndex: 0)
        card.imageBaseURL = baseURL(id)
        context.insert(card)
    }

    private func baseURL(_ id: String) -> URL {
        URL(string: "https://assets.tcgdex.net/en/sv/\(id)")!
    }
}
