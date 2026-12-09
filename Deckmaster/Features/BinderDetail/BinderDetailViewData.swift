import Foundation

/// A binder's cards in its order, or sorted, with what the collection holds of each.
struct BinderDetailViewData {
    struct Item: Identifiable, Hashable {
        /// The card id.
        let id: String
        let name: String
        let imageBaseURL: URL?
        let quantity: Int
        let isOnCover: Bool
    }

    let items: [Item]

    init(binder: Binder, catalog: [CatalogCard], owned: [OwnedCard], sets: [CatalogSet] = [], sort: CardSortOrder = .custom) {
        let cardsByID = Dictionary(catalog.map { ($0.cardID, $0) }, uniquingKeysWith: { first, _ in first })
        let quantities = owned.reduce(into: [String: Int]()) { $0[$1.cardID, default: 0] += $1.quantity }
        let slots = Dictionary((binder.cards ?? []).map { ($0.cardID, $0) }, uniquingKeysWith: { first, _ in first })
        let releaseDates = sets.reduce(into: [String: Date]()) { $0[$1.setID] = $1.releaseDate }
        let cover = Set(binder.coverCardIDs)
        let entries = binder.uniqueCardIDs.map { cardID in
            let card = cardsByID[cardID]
            let item = Item(
                id: cardID,
                name: card?.name ?? slots[cardID]?.name ?? cardID,
                imageBaseURL: card?.imageBaseURL,
                quantity: quantities[cardID, default: 0],
                isOnCover: cover.contains(cardID)
            )
            let sortable = SortableCard(cardID: cardID, setID: card?.setID ?? slots[cardID]?.setID ?? "", name: item.name, category: card?.category)
            return (item: item, sortable: sortable)
        }
        items = CardSorting.sorted(entries, by: sort, releaseDates: releaseDates, card: \.sortable).map(\.item)
    }

    /// One proxy per card, in the order shown. Only the exact printing counts
    /// as owned, as in the grid: a card greyed out here is a card printed.
    var proxyCards: [ProxyCard] {
        items.map { ProxyCard(cardID: $0.id, name: $0.name, count: 1, owned: $0.quantity, imageBaseURL: $0.imageBaseURL) }
    }
}
