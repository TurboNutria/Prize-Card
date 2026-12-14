import Foundation

/// Writes decks and custom archetypes. Screens read them with `@Query`.
/// Decks are addressed by `uuid`, which is stable across devices.
protocol DeckRepository {
    /// A new deck with its first version.
    @discardableResult
    func createDeck(name: String, format: GameFormat, heroCardID: String?, archetypeID: String?, cards: [DeckEntry]) throws -> UUID
    /// Saves an edited list into the current version or a new one, as `VersioningPolicy` decides.
    /// Passing the original list as `suggestionBase` commits a suggestion
    /// as a new version only if that list is still current.
    /// A hero or background card in `replacements` follows its replacement;
    /// one that left the list otherwise falls back to a suggestion or none.
    @discardableResult
    func saveList(
        _ cards: [DeckEntry], deckID: UUID, replacements: [String: String], suggestionBase: [DeckEntry]?
    ) throws -> VersionSaveAction
    func updateSettings(_ settings: DeckSettings, deckID: UUID) throws
    func setArchived(_ isArchived: Bool, deckID: UUID) throws
    func setFavorite(_ isFavorite: Bool, deckID: UUID) throws
    /// Deletes the deck and its versions. Matches and tournaments keep the deck's name (M3).
    func deleteDeck(deckID: UUID) throws
    /// Returns the new archetype's id.
    @discardableResult
    func createArchetype(name: String, iconCardID: String?) throws -> String
    /// Matches logged against it take the new name too.
    func renameArchetype(_ archetypeID: String, to name: String) throws
    /// Moves the custom archetype's decks and matches to `targetID`, a custom
    /// or Limitless archetype, then deletes it.
    func mergeArchetype(_ archetypeID: String, into targetID: String) throws
    /// Decks lose it; matches keep it with the name they were logged with.
    func deleteArchetype(_ archetypeID: String) throws
    /// Two devices that edit a deck offline each save the next version under
    /// the same number, and iCloud brings both. This numbers a deck's
    /// versions again in the order they were made, so every device agrees.
    func renumberClashingVersions() throws
}

extension DeckRepository {
    @discardableResult
    func saveList(_ cards: [DeckEntry], deckID: UUID, replacements: [String: String] = [:]) throws -> VersionSaveAction {
        try saveList(cards, deckID: deckID, replacements: replacements, suggestionBase: nil)
    }

    @discardableResult
    func createDeck(name: String, format: GameFormat, heroCardID: String?, cards: [DeckEntry]) throws -> UUID {
        try createDeck(name: name, format: format, heroCardID: heroCardID, archetypeID: nil, cards: cards)
    }

    @discardableResult
    func createDeck(name: String, format: GameFormat, cards: [DeckEntry]) throws -> UUID {
        try createDeck(name: name, format: format, heroCardID: nil, archetypeID: nil, cards: cards)
    }
}
