import Foundation
import SwiftData
import Testing
@testable import Deckmaster

struct EditDeckListViewModelTests {
    private let context: ModelContext
    private let deckID: UUID
    private let viewModel: EditDeckListViewModel
    private let list: [DeckEntry] = [.pokemon("Dreepy", 4, id: "sv06-128"), .trainer("Iono", 4, id: "sv02-185")]

    init() throws {
        context = ModelContext(try StoreFactory.makeContainer(at: .inMemory))
        let decks = SwiftDataDeckRepository(context: context)
        deckID = try decks.createDeck(name: "Dragapult", format: .standard, cards: list)
        viewModel = EditDeckListViewModel(deckID: deckID, entries: list, format: .standard, hasMatches: false, saveDeckList: SaveDeckListUseCase(decks: decks))
    }

    @Test func changesStayInTheDraftUntilSaved() throws {
        viewModel.setCount(2, of: "sv02-185")
        viewModel.add(PickedCard(entry: .trainer("Boss's Orders", 1, id: "me01-114"), printing: PrintingReference(setCode: "MEG", number: "114"), imageBaseURL: nil))

        #expect(viewModel.hasChanges)
        #expect(viewModel.draft.cardCount == 7)
        #expect(try storedCounts() == [4, 4])

        #expect(viewModel.save())
        #expect(try storedCounts() == [4, 2, 1])
    }

    @Test func sectionsFollowTheCategoryOrder() {
        viewModel.add(PickedCard(entry: .basicEnergy("Psychic Energy", 1, id: "sve-5"), printing: PrintingReference(setCode: "SVE", number: "5"), imageBaseURL: nil))
        #expect(viewModel.sections.map(\.category) == [.pokemon, .trainer, .energy])
    }

    @Test func dropAddsOneCopyOnlyToItsSourceDraft() throws {
        let card = PickedCard(entry: list[0], printing: PrintingReference(setCode: "TWM", number: "128"), imageBaseURL: nil)
        let token = viewModel.beginDrag(card)
        viewModel.acceptDrop("unrelated")
        #expect(!viewModel.canUndo)
        viewModel.acceptDrop(token)
        viewModel.acceptDrop(token)
        #expect(viewModel.draft.count(of: "sv06-128") == 5)
        #expect(try storedCounts() == [4, 4])

        viewModel.remove("sv06-128")
        viewModel.undo()
        #expect(viewModel.draft.count(of: "sv06-128") == 5)
        viewModel.undo()
        #expect(!viewModel.hasChanges)
        #expect(!viewModel.canUndo)
    }

    @Test func addingAtTheCopyLimitDoesNotConsumeUndo() {
        viewModel.setCount(viewModel.maxCopies, of: "sv06-128")
        viewModel.add(PickedCard(entry: list[0], printing: PrintingReference(setCode: "TWM", number: "128"), imageBaseURL: nil))
        #expect(viewModel.draft.count(of: "sv06-128") == viewModel.maxCopies)
        viewModel.undo()
        #expect(!viewModel.hasChanges)
    }

    @Test func copiesAreCapped() {
        viewModel.setCount(99, of: "sv02-185")
        #expect(viewModel.draft.count(of: "sv02-185") == viewModel.maxCopies)
    }

    @Test func withoutChangesNothingIsSaved() throws {
        #expect(!viewModel.hasChanges)
        #expect(viewModel.save())
        #expect(try storedCounts() == [4, 4])
    }

    @Test func cardsWithoutDetailsKeepTheirStoredSection() throws {
        let decks = SwiftDataDeckRepository(context: context)
        let withoutDetails: [DeckEntry] = [DeckEntry(cardID: "sv06-128", name: "Dreepy", count: 4), .trainer("Iono", 4, id: "sv02-185")]
        let viewModel = EditDeckListViewModel(
            deckID: deckID, entries: withoutDetails, storedSections: ["sv06-128": .pokemon],
            format: .standard, hasMatches: false, saveDeckList: SaveDeckListUseCase(decks: decks)
        )
        #expect(viewModel.sections.map(\.category) == [.pokemon, .trainer])

        viewModel.setCount(3, of: "sv06-128")
        #expect(viewModel.save())

        let id = deckID
        let deck = try #require(try context.fetch(FetchDescriptor<Deck>(predicate: #Predicate { $0.uuid == id })).first)
        #expect(deck.currentVersion?.sortedCards.map(\.section) == [.pokemon, .trainer])
    }

    private func storedCounts() throws -> [Int] {
        let id = deckID
        let deck = try #require(try context.fetch(FetchDescriptor<Deck>(predicate: #Predicate { $0.uuid == id })).first)
        return deck.currentVersion?.sortedCards.map(\.count) ?? []
    }
}
