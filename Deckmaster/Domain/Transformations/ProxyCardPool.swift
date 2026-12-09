import Foundation

/// Proxies for several decks at once. Copies of a card add up across the
/// decks and the collection counts once (`MissingCards`), so two decks that
/// each run four of a card you own two of need six. The cards come grouped,
/// Pokémon first, then by name, so every copy of a card prints together.
nonisolated enum ProxyCardPool {
    static func cards(
        lists: [[DeckEntry]],
        owned: [OwnedCopies],
        imageBaseURLs: [String: URL],
        setIDs: [String: String]
    ) -> [ProxyCard] {
        let entries = lists.flatMap(\.self)
        let missing = MissingCards(deck: entries, owned: owned)
        var seen = Set<String>()
        let pooled = entries.filter { seen.insert($0.cardID).inserted }.map { entry in
            let availability = missing[entry.cardID]
            let card = ProxyCard(
                cardID: entry.cardID,
                name: entry.name,
                count: availability?.needed ?? entry.count,
                owned: availability?.owned ?? .zero,
                imageBaseURL: imageBaseURLs[entry.cardID]
            )
            let sortable = SortableCard(cardID: entry.cardID, setID: setIDs[entry.cardID] ?? "", name: entry.name, category: entry.category)
            return (card: card, sortable: sortable)
        }
        return CardSorting.sorted(pooled, by: .name, releaseDates: [:], card: \.sortable).map(\.card)
    }
}
