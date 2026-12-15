import Foundation
import SwiftData

final class SwiftDataBinderRepository: BinderRepository {
    private enum Constants {
        static let coverLimit = 4
    }

    private let context: ModelContext

    private let onFirstBinder: (() -> Void)?

    init(context: ModelContext, onFirstBinder: (() -> Void)? = nil) {
        self.onFirstBinder = onFirstBinder
        self.context = context
    }

    func createBinder(name: String) throws -> UUID {
        let last = try context.fetch(FetchDescriptor<Binder>()).map(\.sortOrder).max() ?? -1
        let binder = Binder(name: name, sortOrder: last + 1)
        context.insert(binder)
        try context.save()
        if last == -1 { onFirstBinder?() }
        return binder.uuid
    }

    func renameBinder(_ binderID: UUID, to name: String) throws {
        try edit(binderID) { $0.name = name }
    }

    func setCover(_ cardIDs: [String], binderID: UUID) throws {
        try edit(binderID) { binder in
            let inBinder = Set((binder.cards ?? []).map(\.cardID))
            var seen = Set<String>()
            binder.coverCardIDs = Array(
                cardIDs.filter { inBinder.contains($0) && seen.insert($0).inserted }.prefix(Constants.coverLimit)
            )
        }
    }

    func deleteBinder(_ binderID: UUID) throws {
        for binder in try binders(binderID) {
            context.delete(binder)
        }
        try context.save()
    }

    func reorderBinders(_ binderIDs: [UUID]) throws {
        let all = try context.fetch(FetchDescriptor<Binder>())
        let order = Dictionary(binderIDs.enumerated().map { ($1, $0) }, uniquingKeysWith: { first, _ in first })
        for binder in all {
            if let position = order[binder.uuid] { binder.sortOrder = position }
        }
        try context.save()
    }

    func add(_ cards: [CollectibleCard], toBinder binderID: UUID) throws {
        try edit(binderID) { binder in
            let existing = binder.cards ?? []
            var seen = Set(existing.map(\.cardID))
            var position = (existing.map(\.position).max() ?? -1) + 1
            for card in cards where seen.insert(card.cardID).inserted {
                let slot = BinderCard(cardID: card.cardID, name: card.name, setID: card.setID, position: position)
                context.insert(slot)
                slot.binder = binder
                position += 1
            }
        }
    }

    func remove(cardID: String, fromBinder binderID: UUID) throws {
        try edit(binderID) { binder in
            for slot in binder.cards ?? [] where slot.cardID == cardID {
                context.delete(slot)
            }
            binder.coverCardIDs.removeAll { $0 == cardID }
        }
    }

    func reorderCards(_ cardIDs: [String], inBinder binderID: UUID) throws {
        try edit(binderID) { binder in
            let order = Dictionary(cardIDs.enumerated().map { ($1, $0) }, uniquingKeysWith: { first, _ in first })
            for slot in binder.cards ?? [] {
                if let position = order[slot.cardID] { slot.position = position }
            }
        }
    }

    /// iCloud can bring the same binder twice; the edit goes to all of them.
    private func edit(_ binderID: UUID, _ change: (Binder) -> Void) throws {
        for binder in try binders(binderID) {
            change(binder)
            binder.updatedAt = .now
        }
        try context.save()
    }

    private func binders(_ binderID: UUID) throws -> [Binder] {
        try context.fetch(FetchDescriptor<Binder>(predicate: #Predicate { $0.uuid == binderID }))
    }
}
