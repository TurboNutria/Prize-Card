import Foundation
import SwiftData
import Testing
@testable import Deckmaster

struct NewDeckViewModelTests {
    private let container: ModelContainer
    private let viewModel: NewDeckViewModel

    init() throws {
        container = try StoreFactory.makeContainer(at: .inMemory)
        viewModel = NewDeckViewModel(
            createDeck: CreateDeckUseCase(decks: SwiftDataDeckRepository(context: ModelContext(container))),
            resolveDeckList: ResolveDeckListUseCase(resolver: CardResolver(modelContainer: container), cardDetails: FakeCardDetailsLoader()),
            refreshArchetypes: RefreshArchetypesUseCase(updater: ArchetypeCatalogUpdater(
                indexer: ArchetypeIndexer(modelContainer: container, client: FakeLimitlessClient()),
                defaults: .scratch
            ))
        )
    }

    @Test func anEmptyDeckWithoutANameGetsTheDefaultOne() throws {
        viewModel.format = .expanded

        let id = try #require(viewModel.createEmptyDeck())

        let deck = try #require(try ModelContext(container).fetch(FetchDescriptor<Deck>(predicate: #Predicate { $0.uuid == id })).first)
        #expect(deck.name == String(localized: .newDeckDefaultNameLabel))
        #expect(deck.format == .expanded)
    }

    @Test func anEmptyDeckTakesThePickedArchetype() throws {
        viewModel.archetypeID = "custom-gholdengo"

        let id = try #require(viewModel.createEmptyDeck())

        let deck = try #require(try ModelContext(container).fetch(FetchDescriptor<Deck>(predicate: #Predicate { $0.uuid == id })).first)
        #expect(deck.archetypeID == "custom-gholdengo")
    }

    @Test func onlyAListWithCardsCanBeReviewed() {
        #expect(!viewModel.canReview)
        viewModel.pastedText = "Pokémon: 0\nTotal Cards: 0\n"
        #expect(!viewModel.canReview)
        viewModel.pastedText = "4 Iono PAL 185"
        #expect(viewModel.canReview)
    }
}
