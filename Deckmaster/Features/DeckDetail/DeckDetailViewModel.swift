import Foundation
import Observation

/// The deck page reads the deck with `@Query`. This downloads the card
/// details its rules need and saves the changes made from the page.
@Observable
final class DeckDetailViewModel {
    let deckID: UUID
    private(set) var actionError: LocalizedStringResource?
    /// Every suggestion on screen uses the same starting list.
    private(set) var isApplyingSuggestion = false
    private(set) var appliedSuggestion: ApplyDeckFixUseCase.Applied?
    /// The model's order and sentences for the suggestions it was last given.
    private var explanationRequest: ExplainSuggestionsUseCase.Request?
    private(set) var explanations: SuggestionExplanations?

    private let loadCardDetails: LoadCardDetailsUseCase
    private let saveDeckList: SaveDeckListUseCase
    private let updateDeckSettings: UpdateDeckSettingsUseCase
    private let setDeckArchived: SetDeckArchivedUseCase
    private let setDeckFavorite: SetDeckFavoriteUseCase
    private let deleteDeck: DeleteDeckUseCase
    private let applyDeckFix: ApplyDeckFixUseCase
    private let explainSuggestions: ExplainSuggestionsUseCase

    init(
        deckID: UUID,
        loadCardDetails: LoadCardDetailsUseCase,
        saveDeckList: SaveDeckListUseCase,
        updateDeckSettings: UpdateDeckSettingsUseCase,
        setDeckArchived: SetDeckArchivedUseCase,
        setDeckFavorite: SetDeckFavoriteUseCase,
        deleteDeck: DeleteDeckUseCase,
        applyDeckFix: ApplyDeckFixUseCase,
        explainSuggestions: ExplainSuggestionsUseCase
    ) {
        self.deckID = deckID
        self.loadCardDetails = loadCardDetails
        self.saveDeckList = saveDeckList
        self.updateDeckSettings = updateDeckSettings
        self.setDeckArchived = setDeckArchived
        self.setDeckFavorite = setDeckFavorite
        self.deleteDeck = deleteDeck
        self.applyDeckFix = applyDeckFix
        self.explainSuggestions = explainSuggestions
    }

    convenience init(deckID: UUID, dependencies: AppDependencies) {
        self.init(
            deckID: deckID,
            loadCardDetails: LoadCardDetailsUseCase(cardDetails: dependencies.cardDetails),
            saveDeckList: SaveDeckListUseCase(decks: dependencies.decks),
            updateDeckSettings: UpdateDeckSettingsUseCase(decks: dependencies.decks),
            setDeckArchived: SetDeckArchivedUseCase(decks: dependencies.decks),
            setDeckFavorite: SetDeckFavoriteUseCase(decks: dependencies.decks),
            deleteDeck: DeleteDeckUseCase(decks: dependencies.decks),
            applyDeckFix: ApplyDeckFixUseCase(
                resolveDeckList: ResolveDeckListUseCase(resolver: dependencies.resolver, cardDetails: dependencies.cardDetails),
                saveDeckList: SaveDeckListUseCase(decks: dependencies.decks)
            ),
            explainSuggestions: dependencies.explainSuggestions
        )
    }

    /// Best effort: offline, the page shows what it has and says which rules
    /// it couldn't check. The loader skips details that are still fresh.
    func loadDetails(for cardIDs: [String]) async {
        guard !cardIDs.isEmpty else { return }
        try? await loadCardDetails.execute(cardIDs: cardIDs)
    }

    func remove(_ cardID: String, from entries: [DeckEntry]) {
        var draft = DeckListDraft(entries)
        draft.remove(cardID)
        save(draft)
    }

    /// For another printing or another card: it keeps the copies.
    func replace(_ cardID: String, with picked: PickedCard, in entries: [DeckEntry]) {
        var draft = DeckListDraft(entries)
        draft.replace(cardID, with: picked.entry)
        save(draft, replacements: [cardID: picked.entry.cardID])
    }

    /// Adds the suggestion's copies. Once saved, the deck no longer triggers it.
    func apply(_ suggestion: DeckSuggestion, to entries: [DeckEntry], format: GameFormat) async {
        guard let fix = suggestion.fix, !isApplyingSuggestion else { return }
        isApplyingSuggestion = true
        defer { isApplyingSuggestion = false }
        do {
            appliedSuggestion = try await applyDeckFix.execute(fix, to: entries, deckID: deckID, format: format)
            actionError = nil
        } catch is CancellationError {
            return
        } catch {
            actionError = userMessage(for: error)
        }
    }

    /// Run whenever the suggestions change. Until the model answers (or if it
    /// can't), the page shows them in their own order and words.
    func explain(_ request: ExplainSuggestionsUseCase.Request) async {
        guard !Task.isCancelled else { return }
        explanationRequest = request
        explanations = nil
        let result = await explainSuggestions.execute(request)
        guard !Task.isCancelled, request == explanationRequest else { return }
        explanations = result
    }

    func explanations(for request: ExplainSuggestionsUseCase.Request) -> SuggestionExplanations? {
        request == explanationRequest ? explanations : nil
    }

    func setArchived(_ isArchived: Bool) {
        perform { try setDeckArchived.execute(isArchived, deckID: deckID) }
    }

    func setFavorite(_ isFavorite: Bool) {
        perform { try setDeckFavorite.execute(isFavorite, deckID: deckID) }
    }

    /// False when deleting failed; the error is shown on the page.
    func delete() -> Bool {
        perform { try deleteDeck.execute(deckID: deckID) }
    }

    func makeEditList(entries: [DeckEntry], storedSections: [String: CardCategory], format: GameFormat, hasMatches: Bool) -> EditDeckListViewModel {
        EditDeckListViewModel(
            deckID: deckID, entries: entries, storedSections: storedSections,
            format: format, hasMatches: hasMatches, saveDeckList: saveDeckList
        )
    }

    func makeSettings(_ settings: DeckSettings, cardIDs: [String]) -> DeckSettingsViewModel {
        DeckSettingsViewModel(
            deckID: deckID,
            settings: settings,
            cardIDs: cardIDs,
            updateDeckSettings: updateDeckSettings
        )
    }

    private func save(_ draft: DeckListDraft, replacements: [String: String] = [:]) {
        perform { try saveDeckList.execute(draft, deckID: deckID, replacements: replacements) }
    }

    @discardableResult
    private func perform(_ action: () throws -> Void) -> Bool {
        do {
            try action()
            actionError = nil
            return true
        } catch {
            actionError = userMessage(for: error)
            return false
        }
    }
}
