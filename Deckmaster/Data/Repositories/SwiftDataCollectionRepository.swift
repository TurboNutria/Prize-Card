import Foundation
import SwiftData

final class SwiftDataCollectionRepository: CollectionRepository {
    private let context: ModelContext

    private let onSetCompleted: ((String) -> Void)?

    init(context: ModelContext, onSetCompleted: ((String) -> Void)? = nil) {
        self.onSetCompleted = onSetCompleted
        self.context = context
    }

    func add(_ count: Int, of card: CollectibleCard, variant: CardVariant) throws {
        let owned = try rows(cardID: card.cardID, variant: variant).reduce(0) { $0 + $1.quantity }
        try setQuantity(owned + count, of: card, variant: variant)
    }

    func setQuantity(_ quantity: Int, of card: CollectibleCard, variant: CardVariant) throws {
        let rows = try rows(cardID: card.cardID, variant: variant)
        if quantity <= 0 {
            for row in rows { context.delete(row) }
        } else if let row = merge(rows) {
            row.quantity = quantity
            copy(card, into: row)
        } else {
            let row = OwnedCard(cardID: card.cardID, variant: variant, quantity: quantity)
            copy(card, into: row)
            context.insert(row)
        }
        try context.save()
        if let onSetCompleted, quantity > 0, rows.isEmpty,
           (try? completedSet(byAdding: card)) == true {
            onSetCompleted(card.setID)
        }
    }

    // Only local inserts can earn this cue. Sync and catalog refreshes stay silent.
    private func completedSet(byAdding card: CollectibleCard) throws -> Bool {
        let id = card.setID
        let sets = FetchDescriptor<CatalogSet>(predicate: #Predicate { $0.setID == id })
        guard let count = try context.fetch(sets).first?.officialCardCount, count > 0 else { return false }
        let query = FetchDescriptor<OwnedCard>(predicate: #Predicate { $0.setID == id })
        guard try context.fetchCount(query) >= count else { return false }
        let entries = try context.fetch(query).map(\.progressEntry)
        let main = entries.filter { SetProgress.isInMainSet(number: $0.number, officialCount: count) }
        return main.count(where: { $0.cardID == card.cardID }) == 1
            && Set(main.map(\.cardID)).count == count
    }

    func setFeatured(_ isFeatured: Bool, cardID: String) throws {
        let rows = try context.fetch(FetchDescriptor<OwnedCard>(predicate: #Predicate { $0.cardID == cardID }))
        for row in rows {
            row.isFeatured = isFeatured
        }
        try context.save()
    }

    func mergeDuplicates() throws {
        let all = try context.fetch(FetchDescriptor<OwnedCard>(sortBy: [SortDescriptor(\.addedAt)]))
        let groups = Dictionary(grouping: all) { [$0.cardID, $0.variantRaw] }
        let duplicated = groups.values.filter { $0.count > 1 }
        // Saving only when something merged keeps this from writing, and
        // waking the change watcher again, every time it runs.
        guard !duplicated.isEmpty else { return }
        for rows in duplicated {
            merge(rows)
        }
        try context.save()
    }

    /// Keeps the oldest row with the sum of all of them, and deletes the rest.
    /// Expects `rows` sorted by `addedAt`.
    @discardableResult
    private func merge(_ rows: [OwnedCard]) -> OwnedCard? {
        guard let kept = rows.first else { return nil }
        for duplicate in rows.dropFirst() {
            kept.quantity += duplicate.quantity
            kept.isFeatured = kept.isFeatured || duplicate.isFeatured
            kept.functionalKey = kept.functionalKey ?? duplicate.functionalKey
            context.delete(duplicate)
        }
        return kept
    }

    private func copy(_ card: CollectibleCard, into row: OwnedCard) {
        row.setID = card.setID
        row.name = card.name
        if let key = card.functionalKey {
            row.functionalKey = key.rawValue
        }
    }

    private func rows(cardID: String, variant: CardVariant) throws -> [OwnedCard] {
        let variantRaw = variant.rawValue
        let descriptor = FetchDescriptor<OwnedCard>(
            predicate: #Predicate { $0.cardID == cardID && $0.variantRaw == variantRaw },
            sortBy: [SortDescriptor(\.addedAt)]
        )
        return try context.fetch(descriptor)
    }
}
