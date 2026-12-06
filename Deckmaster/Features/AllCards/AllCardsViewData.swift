import Foundation

/// Every card in the collection, one cell per printing with its copies. By
/// set, a section per set, newest first, its cards in collector order. By
/// name, Pokémon, Trainers and Energy as a deck groups them, each sorted by name.
struct AllCardsViewData {
    struct Item: Identifiable, Equatable {
        /// The card id.
        let id: String
        let name: String
        let imageBaseURL: URL?
        let quantity: Int
    }

    enum Heading: Equatable {
        case set(id: String, name: String, symbolURL: URL?)
        /// Nil for cards whose category isn't known yet.
        case category(CardCategory?)
    }

    struct Section: Identifiable, Equatable {
        let heading: Heading
        let items: [Item]

        var id: String {
            switch heading {
            case .set(let id, _, _): "set." + id
            case .category(let category): "category." + (category?.rawValue ?? "")
            }
        }
    }

    private struct Entry {
        let item: Item
        let sortable: SortableCard
        /// Position in its set's list; nil while the catalog doesn't have the card.
        let sortIndex: Int?
    }

    let sections: [Section]
    /// Different printings owned, not copies.
    let cardCount: Int

    /// `sort` is by set or by name; custom has no meaning here and sorts by set.
    init(owned: [OwnedCard], catalog: [CatalogCard], sets: [CatalogSet], sort: CardSortOrder) {
        let catalogByID = Dictionary(catalog.map { ($0.cardID, $0) }, uniquingKeysWith: { first, _ in first })
        let setsByID = Dictionary(sets.map { ($0.setID, $0) }, uniquingKeysWith: { first, _ in first })
        // iCloud can duplicate rows, and each variant has its own: one cell per card.
        var copies: [String: (setID: String, name: String, quantity: Int)] = [:]
        for copy in owned where copy.quantity > 0 {
            copies[copy.cardID, default: (copy.setID, copy.name, 0)].quantity += copy.quantity
        }
        let entries = copies.map { cardID, copy in
            let card = catalogByID[cardID]
            let name = card?.name ?? (copy.name.isEmpty ? cardID : copy.name)
            return Entry(
                item: Item(id: cardID, name: name, imageBaseURL: card?.imageBaseURL, quantity: copy.quantity),
                sortable: SortableCard(cardID: cardID, setID: card?.setID ?? copy.setID, name: name, category: card?.category),
                sortIndex: card?.sortIndex
            )
        }
        cardCount = entries.count
        switch sort {
        case .name:
            sections = Self.byCategory(entries, sets: sets)
        case .set, .custom:
            sections = Self.bySet(entries, setsByID: setsByID)
        }
    }

    private static func bySet(_ entries: [Entry], setsByID: [String: CatalogSet]) -> [Section] {
        let grouped = Dictionary(grouping: entries, by: \.sortable.setID)
        // Newest first, as the collection lists its sets.
        let setIDs = grouped.keys.sorted { lhs, rhs in
            let left = setsByID[lhs]?.releaseDate ?? .distantPast
            let right = setsByID[rhs]?.releaseDate ?? .distantPast
            return (left, rhs) > (right, lhs)
        }
        return setIDs.map { setID in
            let set = setsByID[setID]
            let items = (grouped[setID] ?? [])
                .sorted { ($0.sortIndex ?? .max, $0.item.id) < ($1.sortIndex ?? .max, $1.item.id) }
                .map(\.item)
            return Section(heading: .set(id: setID, name: set?.name ?? setID, symbolURL: set?.symbolURL), items: items)
        }
    }

    private static func byCategory(_ entries: [Entry], sets: [CatalogSet]) -> [Section] {
        let releaseDates = sets.reduce(into: [String: Date]()) { $0[$1.setID] = $1.releaseDate }
        let grouped = Dictionary(grouping: entries, by: \.sortable.category)
        let order: [CardCategory?] = CardCategory.allCases + [nil]
        return order.compactMap { category in
            grouped[category].map { entries in
                let items = CardSorting.sorted(entries, by: .name, releaseDates: releaseDates, card: \.sortable).map(\.item)
                return Section(heading: .category(category), items: items)
            }
        }
    }
}
