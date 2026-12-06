import Foundation

/// Orders cards by name or by set, always Pokémon first, then Trainers, then
/// Energy, then cards whose category isn't known yet. Set order is oldest set
/// first, then collector number as printed, so "TG05" follows "195" and "2"
/// comes before "10". Custom order leaves the cards as they are.
nonisolated enum CardSorting {
    static func sorted<Item>(
        _ items: [Item],
        by order: CardSortOrder,
        releaseDates: [String: Date],
        card: (Item) -> SortableCard
    ) -> [Item] {
        guard order != .custom else { return items }
        return items
            .map { (item: $0, card: card($0)) }
            .sorted { precedes($0.card, $1.card, by: order, releaseDates: releaseDates) }
            .map(\.item)
    }

    private static func precedes(_ lhs: SortableCard, _ rhs: SortableCard, by order: CardSortOrder, releaseDates: [String: Date]) -> Bool {
        let left = rank(lhs.category)
        let right = rank(rhs.category)
        if left != right { return left < right }
        switch order {
        case .custom:
            return false
        case .name:
            let comparison = lhs.name.localizedStandardCompare(rhs.name)
            return comparison == .orderedSame ? bySet(lhs, rhs, releaseDates: releaseDates) : comparison == .orderedAscending
        case .set:
            return bySet(lhs, rhs, releaseDates: releaseDates)
        }
    }

    private static func rank(_ category: CardCategory?) -> Int {
        category.flatMap { CardCategory.allCases.firstIndex(of: $0) } ?? CardCategory.allCases.count
    }

    private static func bySet(_ lhs: SortableCard, _ rhs: SortableCard, releaseDates: [String: Date]) -> Bool {
        if lhs.setID != rhs.setID {
            let left = releaseDates[lhs.setID] ?? .distantFuture
            let right = releaseDates[rhs.setID] ?? .distantFuture
            return left != right ? left < right : lhs.setID < rhs.setID
        }
        let left = lhs.number
        let right = rhs.number
        if left.prefix != right.prefix { return left.prefix < right.prefix }
        if left.value != right.value { return (left.value ?? .max) < (right.value ?? .max) }
        return left.suffix < right.suffix
    }
}
