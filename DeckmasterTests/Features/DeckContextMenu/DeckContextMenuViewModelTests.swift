import Foundation
import SwiftData
import Testing
@testable import Deckmaster

struct DeckContextMenuViewModelTests {
    @Test func favoritingSavesTheDeck() throws {
        let context = ModelContext(try StoreFactory.makeContainer(at: .inMemory))
        let decks = SwiftDataDeckRepository(context: context)
        let deckID = try decks.createDeck(name: "Dragapult", format: .standard, heroCardID: nil, cards: [])
        let viewModel = DeckContextMenuViewModel(deckID: deckID, setDeckFavorite: SetDeckFavoriteUseCase(decks: decks))

        viewModel.setFavorite(true)
        #expect(try favorite(deckID, in: context) == true)

        viewModel.setFavorite(false)
        #expect(try favorite(deckID, in: context) == false)
    }

    @Test func aDeckThatIsGoneIsLeftAlone() throws {
        let context = ModelContext(try StoreFactory.makeContainer(at: .inMemory))
        let viewModel = DeckContextMenuViewModel(deckID: UUID(), setDeckFavorite: SetDeckFavoriteUseCase(decks: SwiftDataDeckRepository(context: context)))

        viewModel.setFavorite(true)

        #expect(try context.fetchCount(FetchDescriptor<Deck>()) == 0)
    }

    private func favorite(_ deckID: UUID, in context: ModelContext) throws -> Bool? {
        try context.fetch(FetchDescriptor<Deck>(predicate: #Predicate { $0.uuid == deckID })).first?.isFavorite
    }
}
