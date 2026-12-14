import Foundation

/// Saves an edited list into the current version, or a new one when the
/// current version has matches or the edit accepts a suggestion.
struct SaveDeckListUseCase {
    private let decks: any DeckRepository

    init(decks: any DeckRepository) {
        self.decks = decks
    }

    /// `replacements` maps a card to the one that took its place, so the
    /// deck's hero and background follow it.
    @discardableResult
    func execute(
        _ draft: DeckListDraft, deckID: UUID, replacements: [String: String] = [:], suggestionBase: [DeckEntry]? = nil
    ) throws -> VersionSaveAction {
        try decks.saveList(draft.entries, deckID: deckID, replacements: replacements, suggestionBase: suggestionBase)
    }
}
