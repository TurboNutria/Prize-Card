import Foundation
import Observation

/// Edits a copy of the list; Done saves it, Cancel drops it.
@Observable
final class EditDeckListViewModel: Identifiable {
    private enum Constants {
        static let maxCopies = 60
    }

    let format: GameFormat
    /// Changing cards on a played version keeps it and saves a new one.
    let hasMatches: Bool
    private(set) var draft: DeckListDraft
    private(set) var saveError: LocalizedStringResource?

    let deckID: UUID
    @ObservationIgnored private var pendingDrag: (token: String, card: PickedCard)?

    func beginDrag(_ card: PickedCard) -> String {
        let token = UUID().uuidString
        pendingDrag = (token, card)
        return token
    }

    func acceptDrop(_ token: String) {
        guard let pendingDrag, pendingDrag.token == token else { return }
        self.pendingDrag = nil
        add(pendingDrag.card)
    }

    private var history: [DeckListDraft] = []

    var canUndo: Bool { !history.isEmpty }

    func undo() {
        guard let previous = history.popLast() else { return }
        draft = previous
        saveError = nil
    }

    private func edit(_ update: (inout DeckListDraft) -> Void) {
        let previous = draft
        update(&draft)
        guard previous != draft else { return }
        history.append(previous)
        saveError = nil
    }

    private let original: DeckListDraft
    /// The section each card is stored under, for cards whose details haven't
    /// arrived yet: entries leave their category nil so the rules know what
    /// they can't check, but the list still sorts them and keeps the section.
    private let storedSections: [String: CardCategory]
    private let saveDeckList: SaveDeckListUseCase

    init(
        deckID: UUID,
        entries: [DeckEntry],
        storedSections: [String: CardCategory] = [:],
        format: GameFormat,
        hasMatches: Bool,
        saveDeckList: SaveDeckListUseCase
    ) {
        self.deckID = deckID
        self.format = format
        self.hasMatches = hasMatches
        self.draft = DeckListDraft(entries)
        self.original = DeckListDraft(entries)
        self.storedSections = storedSections
        self.saveDeckList = saveDeckList
    }

    var maxCopies: Int {
        Constants.maxCopies
    }

    var hasChanges: Bool {
        draft != original
    }

    var completesDeck: Bool {
        validation.isValid && !DeckValidator.validate(original.entries, format: format).isValid
    }

    var validation: DeckValidation {
        DeckValidator.validate(draft.entries, format: format)
    }

    /// Pokémon, Trainer, Energy, then cards whose category is unknown.
    var sections: [(category: CardCategory?, entries: [DeckEntry])] {
        let order: [CardCategory?] = CardCategory.allCases + [nil]
        return order.compactMap { category in
            let entries = draft.entries.filter { section(of: $0) == category }
            return entries.isEmpty ? nil : (category, entries)
        }
    }

    func setCount(_ count: Int, of cardID: String) {
        edit { $0.setCount(min(count, Constants.maxCopies), of: cardID) }
    }

    func remove(_ cardID: String) {
        edit { $0.remove(cardID) }
    }

    func add(_ picked: PickedCard) {
        guard draft.count(of: picked.entry.cardID) < maxCopies else { return }
        edit { $0.add(picked.entry) }
    }

    /// False when saving failed; the error is shown and the sheet stays.
    func save() -> Bool {
        guard hasChanges else { return true }
        do {
            try saveDeckList.execute(DeckListDraft(draft.entries.map(withSection)), deckID: deckID)
            saveError = nil
            return true
        } catch {
            saveError = userMessage(for: error)
            return false
        }
    }

    private func section(of entry: DeckEntry) -> CardCategory? {
        entry.category ?? storedSections[entry.cardID]
    }

    /// Saving a nil category would drop the stored section.
    private func withSection(_ entry: DeckEntry) -> DeckEntry {
        guard entry.category == nil, let section = storedSections[entry.cardID] else { return entry }
        return DeckEntry(
            cardID: entry.cardID, name: entry.name, count: entry.count, category: section, functionalKey: entry.functionalKey,
            traits: entry.traits, standardLegality: entry.standardLegality, expandedLegality: entry.expandedLegality
        )
    }
}
