import Foundation

/// Creates a deck, empty or from an imported list, with a hero card picked for it.
struct CreateDeckUseCase {
    private let decks: any DeckRepository

    init(decks: any DeckRepository) {
        self.decks = decks
    }

    func execute(name: String, format: GameFormat, archetypeID: String? = nil) throws -> UUID {
        try decks.createDeck(name: name, format: format, heroCardID: nil, archetypeID: archetypeID, cards: [])
    }

    /// Lines that weren't found are left out. A card without details is stored
    /// under the section the list gave; the details replace it when they arrive.
    /// Without a name, the deck is named after its hero card, else `fallbackName`.
    func execute(
        name: String?,
        fallbackName: String,
        format: GameFormat,
        archetypeID: String? = nil,
        lines: [ResolvedDeckLine]
    ) throws -> UUID {
        let cards = lines.compactMap(\.entryForStorage)
        let heroCardID = HeroCardSuggestion.pick(from: cards)
        let heroName = cards.first { $0.cardID == heroCardID }?.name
        return try decks.createDeck(
            name: name ?? heroName ?? fallbackName,
            format: format,
            heroCardID: heroCardID,
            archetypeID: archetypeID,
            cards: cards
        )
    }
}
