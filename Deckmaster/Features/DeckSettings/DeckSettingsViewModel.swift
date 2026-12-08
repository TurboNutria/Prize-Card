import Foundation
import Observation

/// Name, format, archetype and artwork. Done saves them together.
/// The archetype picker creates new archetypes itself, from its New archetype
/// row or a search.
@Observable
final class DeckSettingsViewModel {
    var settings: DeckSettings
    /// The deck's cards, to choose the hero and background from.
    let cardIDs: [String]
    private(set) var saveError: LocalizedStringResource?

    private let deckID: UUID
    private let previousName: String
    private let updateDeckSettings: UpdateDeckSettingsUseCase

    init(
        deckID: UUID,
        settings: DeckSettings,
        cardIDs: [String],
        updateDeckSettings: UpdateDeckSettingsUseCase
    ) {
        self.deckID = deckID
        self.settings = settings
        self.previousName = settings.name
        self.cardIDs = cardIDs
        self.updateDeckSettings = updateDeckSettings
    }

    /// False when saving failed; the error is shown and the sheet stays.
    func save() -> Bool {
        do {
            try updateDeckSettings.execute(settings, previousName: previousName, deckID: deckID)
            saveError = nil
            return true
        } catch {
            saveError = userMessage(for: error)
            return false
        }
    }
}
