import Foundation
import SwiftData
import Testing
@testable import Deckmaster

struct DeckDetailViewModelTests {
    private let context: ModelContext
    private let details = FakeCardDetailsLoader()
    private let advisor = FakeDeckAdvisor()
    private let deckID: UUID
    private let viewModel: DeckDetailViewModel
    private let list: [DeckEntry] = [.pokemon("Dreepy", 4, id: "sv06-128"), .trainer("Iono", 4, id: "sv02-185")]

    init() throws {
        let container = try StoreFactory.makeContainer(at: .inMemory)
        context = ModelContext(container)
        let set = CatalogSet(setID: "sv06", name: "Twilight Masquerade")
        set.ptcglCode = "TWM"
        set.isStandardLegal = true
        context.insert(set)
        context.insert(CatalogCard(cardID: "sv06-129", setID: "sv06", localID: "129", name: "Drakloak", sortIndex: 1))
        try context.save()
        let decks = SwiftDataDeckRepository(context: context)
        deckID = try decks.createDeck(name: "Dragapult", format: .standard, heroCardID: "sv06-128", cards: list)
        viewModel = DeckDetailViewModel(
            deckID: deckID,
            loadCardDetails: LoadCardDetailsUseCase(cardDetails: details),
            saveDeckList: SaveDeckListUseCase(decks: decks),
            updateDeckSettings: UpdateDeckSettingsUseCase(decks: decks),
            setDeckArchived: SetDeckArchivedUseCase(decks: decks),
            setDeckFavorite: SetDeckFavoriteUseCase(decks: decks),
            deleteDeck: DeleteDeckUseCase(decks: decks),
            applyDeckFix: ApplyDeckFixUseCase(
                resolveDeckList: ResolveDeckListUseCase(resolver: CardResolver(modelContainer: container), cardDetails: details),
                saveDeckList: SaveDeckListUseCase(decks: decks)
            ),
            explainSuggestions: ExplainSuggestionsUseCase(advisor: advisor)
        )
    }

    @Test func loadsTheDeckCardsDetails() async {
        await viewModel.loadDetails(for: ["sv06-128", "sv02-185"])
        #expect(details.requests.value == [["sv06-128", "sv02-185"]])
    }

    @Test func anEmptyDeckLoadsNothing() async {
        await viewModel.loadDetails(for: [])
        #expect(details.requests.value.isEmpty)
    }

    @Test func offlineIsNotAnError() async {
        details.error.value = URLError(.notConnectedToInternet)
        await viewModel.loadDetails(for: ["sv06-128"])
        #expect(details.requests.value.count == 1)
    }

    @Test func applyingASuggestionAddsItsCopies() async throws {
        let fix = DeckFix(line: DeckListEntry(count: 3, name: "Drakloak", reference: PrintingReference(setCode: "TWM", number: "129"), section: .pokemon))

        await viewModel.apply(.staple(name: "Drakloak", listsPlaying: 9, listCount: 10, typicalCount: 3, deckCount: 0, fix: fix), to: list, format: .standard)

        #expect(try cardIDs() == ["sv06-128", "sv06-129", "sv02-185"])
        #expect(try deck().currentVersion?.sortedCards.first { $0.cardID == "sv06-129" }?.count == 3)
        #expect(viewModel.appliedSuggestion == .init(version: 2, cardID: "sv06-129"))
        #expect(viewModel.actionError == nil)
        #expect(!viewModel.isApplyingSuggestion)
    }

    @Test(arguments: [false, true])
    func addAndSwapShowTheNewCardInItsSectionAndPreserveTheOriginalList(swap: Bool) async throws {
        let openDeck = try deck()
        let original = try #require(openDeck.currentVersion)
        let line = DeckListEntry(count: 3, name: "Drakloak", reference: PrintingReference(setCode: "TWM", number: "129"), section: .pokemon)
        let fix = DeckFix(line: line, cuts: swap ? [.init(name: "Iono", count: 3)] : [])
        details.error.value = URLError(.notConnectedToInternet)

        await viewModel.apply(.staple(name: line.name, listsPlaying: 9, listCount: 10, typicalCount: 3, deckCount: 0, fix: fix),
                              to: original.sortedCards.map(\.listEntry), format: .standard)

        let current = try #require(openDeck.currentVersion)
        let data = DeckDetailViewData(cards: current.sortedCards, catalog: try context.fetch(FetchDescriptor<CatalogCard>()),
                                      sets: [], owned: [], format: .standard, now: .now)
        #expect(data.cardCount == (swap ? 8 : 11))
        let pokemon = data.sections.first { $0.category == .pokemon }
        #expect(pokemon?.cells.first { $0.id == "sv06-129" }?.count == 3)
        #expect(data.sections.flatMap(\.cells).first { $0.name == "Iono" }?.count == (swap ? 1 : 4))
        #expect(current.number == 2)
        #expect(openDeck.versions?.count == 2)
        #expect(original.sortedCards.map(\.cardID) == list.map(\.cardID))
        #expect(original.sortedCards.map(\.count) == [4, 4])
    }

    @Test func consecutiveSuggestionsShowMergedCountsAndLeaveEachVersionIntact() async throws {
        let openDeck = try deck()
        let line = DeckListEntry(count: 2, name: "Drakloak", reference: PrintingReference(setCode: "TWM", number: "129"), section: .pokemon)
        let add = DeckSuggestion.missingPreEvolution(card: "Dragapult", evolvesFrom: line.name, fix: DeckFix(line: line))
        await viewModel.apply(add, to: list, format: .standard)
        let second = try #require(openDeck.currentVersion)
        let swap = DeckSuggestion.staple(
            name: line.name, listsPlaying: 9, listCount: 10, typicalCount: 4, deckCount: 2,
            fix: DeckFix(line: line, cuts: [.init(name: "Iono", count: 2)])
        )
        await viewModel.apply(swap, to: second.sortedCards.map(\.listEntry), format: .standard)

        let third = try #require(openDeck.currentVersion)
        #expect(openDeck.versions?.map(\.number).sorted() == [1, 2, 3])
        #expect(second.sortedCards.map(\.count) == [4, 2, 4])
        #expect(third.sortedCards.map(\.count) == [4, 4, 2])
        #expect(viewModel.appliedSuggestion == .init(version: 3, cardID: "sv06-129"))
        let data = DeckDetailViewData(cards: third.sortedCards, catalog: [], sets: [], owned: [], format: .standard, now: .now)
        #expect(data.sections.flatMap(\.cells).filter { $0.id == "sv06-129" }.map(\.count) == [4])
    }

    @Test func aStaleSuggestionCannotOverwriteAnEditMadeDuringLookup() async throws {
        let fix = DeckFix(line: DeckListEntry(count: 2, name: "Drakloak", reference: nil, section: .pokemon))
        viewModel.remove("sv02-185", from: list)
        await viewModel.apply(.missingPreEvolution(card: "Dragapult", evolvesFrom: "Drakloak", fix: fix), to: list, format: .standard)
        #expect(try cardIDs() == ["sv06-128"])
        #expect(try deck().versions?.count == 1)
        #expect(viewModel.actionError?.key == "error.deckChanged.message")
        #expect(viewModel.appliedSuggestion == nil)
    }

    @Test func aSuggestedCardMissingFromTheCatalogShowsAnError() async throws {
        let fix = DeckFix(line: DeckListEntry(count: 4, name: "Not A Card", reference: nil, section: .pokemon))

        await viewModel.apply(.missingPreEvolution(card: "Drakloak", evolvesFrom: "Not A Card", fix: fix), to: list, format: .standard)

        #expect(try cardIDs() == ["sv06-128", "sv02-185"])
        #expect(viewModel.actionError?.key == "error.cardNotFound.message")
        #expect(try deck().versions?.count == 1)
    }

    @Test func explanationsOrderTheSuggestionsAndAnyLeftOutFollow() async {
        let mulligan = DeckSuggestion.mulliganRisk(basicCount: 6, chance: 0.47)
        let staple = DeckSuggestion.staple(
            name: "Rare Candy", listsPlaying: 9, listCount: 10, typicalCount: 4, deckCount: 2,
            fix: DeckFix(line: DeckListEntry(count: 2, name: "Rare Candy", reference: nil, section: .trainer))
        )
        let evolution = DeckSuggestion.missingPreEvolution(
            card: "Drakloak", evolvesFrom: "Dreepy",
            fix: DeckFix(line: DeckListEntry(count: 4, name: "Dreepy", reference: nil, section: .pokemon))
        )
        advisor.explanations.value = SuggestionExplanations(
            order: ["staple-rare candy", "made-up", "mulligan", "staple-rare candy"],
            sentences: ["staple-rare candy": " Evolve faster. ", "mulligan": "  ", "made-up": "Nope"]
        )

        await viewModel.explain(.init([mulligan, staple, evolution], deckName: "Dragapult"))

        let explanations = viewModel.explanations
        #expect(explanations?.ordering([mulligan, staple, evolution]) == [staple, mulligan, evolution])
        #expect(explanations?.sentence(for: staple) == "Evolve faster.")
        #expect(explanations?.sentence(for: mulligan) == nil, "Blank sentences fall back to the facts")
        #expect(advisor.explainRequests.value.first?.map(\.id) == ["mulligan", "staple-rare candy", "evolution-dreepy"])
    }

    @Test func withoutTheModelSuggestionsKeepTheirOwnWords() async {
        advisor.availabilityBox.value = .appleIntelligenceOff

        await viewModel.explain(.init([.mulliganRisk(basicCount: 6, chance: 0.47)], deckName: "Dragapult"))

        #expect(viewModel.explanations == nil)
        #expect(advisor.explainRequests.value.isEmpty)
    }

    @Test func aFailedExplanationIsQuiet() async {
        advisor.error.value = URLError(.cancelled)

        await viewModel.explain(.init([.mulliganRisk(basicCount: 6, chance: 0.47)], deckName: "Dragapult"))

        #expect(viewModel.explanations == nil)
        #expect(viewModel.actionError == nil)
    }

    @Test func explanationsAreReusedOnlyForMatchingFactsAndName() async {
        advisor.explanations.value = .init(order: ["mulligan"], sentences: ["mulligan": "Check the opening hand."])
        let original = ExplainSuggestionsUseCase.Request([.mulliganRisk(basicCount: 6, chance: 0.47)], deckName: "First")
        let changed = ExplainSuggestionsUseCase.Request([.mulliganRisk(basicCount: 5, chance: 0.53)], deckName: "First")
        let renamed = ExplainSuggestionsUseCase.Request([.mulliganRisk(basicCount: 6, chance: 0.47)], deckName: "Second")
        await viewModel.explain(original)
        #expect(viewModel.explanations(for: changed) == nil)
        await viewModel.explain(changed)
        await viewModel.explain(renamed)
        await viewModel.explain(original)
        #expect(advisor.explainRequests.value.count == 3)
        advisor.availabilityBox.value = .appleIntelligenceOff
        await viewModel.explain(original)
        #expect(viewModel.explanations(for: original) == nil)
    }

    @Test func aLateResponseCannotReplaceTheNewExplanation() async {
        let first = ExplainSuggestionsUseCase.Request([.mulliganRisk(basicCount: 6, chance: 0.47)], deckName: "First")
        let second = ExplainSuggestionsUseCase.Request([.mulliganRisk(basicCount: 6, chance: 0.47)], deckName: "Second")
        let started = AsyncStream<Void>.makeStream()
        let resume = AsyncStream<Void>.makeStream()
        advisor.onExplain.value = { name in
            if name == "First" {
                started.continuation.finish()
                for await _ in resume.stream {}
            }
            return SuggestionExplanations(order: ["mulligan"], sentences: ["mulligan": name])
        }
        let old = Task { await viewModel.explain(first) }
        for await _ in started.stream {}
        await viewModel.explain(second)
        resume.continuation.finish()
        await old.value
        #expect(viewModel.explanations(for: second)?.sentences["mulligan"] == "Second")
        #expect(viewModel.explanations(for: first) == nil)
    }

    @Test func aFailedExplanationIsRetried() async {
        let request = ExplainSuggestionsUseCase.Request([.mulliganRisk(basicCount: 6, chance: 0.47)], deckName: "First")
        advisor.error.value = URLError(.notConnectedToInternet)
        await viewModel.explain(request)
        advisor.error.value = nil
        await viewModel.explain(request)
        #expect(advisor.explainRequests.value.count == 2)
        #expect(viewModel.explanations(for: request) != nil)
    }

    @Test func removingACardSavesTheList() throws {
        viewModel.remove("sv02-185", from: list)
        #expect(try cardIDs() == ["sv06-128"])
    }

    @Test func anotherPrintingKeepsTheCopiesAndTheHero() throws {
        let picked = PickedCard(entry: .pokemon("Dreepy", 1, id: "sv08-086"), printing: PrintingReference(setCode: "SSP", number: "086"), imageBaseURL: nil)

        viewModel.replace("sv06-128", with: picked, in: list)

        #expect(try cardIDs() == ["sv08-086", "sv02-185"])
        #expect(try deck().currentVersion?.sortedCards.first?.count == 4)
        #expect(try deck().heroCardID == "sv08-086")
        #expect(viewModel.actionError == nil)
    }

    @Test func archivingCanBeUndone() throws {
        viewModel.setArchived(true)
        #expect(try deck().isArchived)
        viewModel.setArchived(false)
        #expect(try !deck().isArchived)
    }

    @Test func deletingRemovesTheDeckAndItsCards() throws {
        #expect(viewModel.delete())
        #expect(try context.fetch(FetchDescriptor<Deck>()).isEmpty)
        #expect(try context.fetch(FetchDescriptor<DeckCard>()).isEmpty)
    }

    private func deck() throws -> Deck {
        let id = deckID
        return try #require(try context.fetch(FetchDescriptor<Deck>(predicate: #Predicate { $0.uuid == id })).first)
    }

    private func cardIDs() throws -> [String] {
        try deck().currentVersion?.sortedCards.map(\.cardID) ?? []
    }
}
