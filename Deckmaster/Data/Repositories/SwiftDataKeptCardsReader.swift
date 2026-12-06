import CoreData
import Foundation
import SwiftData

/// Finds the trainer's own cards in the main context, and their art in the catalog.
final class SwiftDataKeptCardsReader: KeptCardsReading {
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    func keptCardArt() throws -> KeptCardArt {
        let owned = try context.fetch(FetchDescriptor<OwnedCard>(predicate: #Predicate { $0.quantity > 0 })).map(\.cardID)
        let inBinders = try context.fetch(FetchDescriptor<BinderCard>()).map(\.cardID)
        let covers = try context.fetch(FetchDescriptor<Binder>()).flatMap(\.coverCardIDs)
        let inDecks = try context.fetch(FetchDescriptor<DeckCard>()).map(\.cardID)
        let decks = try context.fetch(FetchDescriptor<Deck>())
        let avatars = try context.fetch(FetchDescriptor<TrainerProfile>()).map(\.avatarCardID)
        let icons = try context.fetch(FetchDescriptor<CustomArchetype>()).map(\.iconCardID)

        let featured = Set((decks.flatMap { [$0.heroCardID, $0.backgroundCardID] } + avatars + icons).compactMap { $0 })
        // Featured cards show in grids and blurred backdrops too, which use low quality.
        let all = featured.union(owned).union(inBinders).union(covers).union(inDecks)
        let urls = try imageBaseURLs(for: all)
        return KeptCardArt(
            lowQuality: Set(all.compactMap { urls[$0] }),
            highQuality: Set(featured.compactMap { urls[$0] })
        )
    }

    /// Any context's save, which covers edits here and catalog updates, and
    /// any write from outside the app's contexts, which is how iCloud imports arrive.
    func changes() -> AsyncStream<Void> {
        AsyncStream(bufferingPolicy: .bufferingNewest(1)) { continuation in
            let saves = Task {
                for await _ in NotificationCenter.default.notifications(named: ModelContext.didSave) {
                    continuation.yield()
                }
            }
            let imports = Task {
                for await _ in NotificationCenter.default.notifications(named: .NSPersistentStoreRemoteChange) {
                    continuation.yield()
                }
            }
            continuation.onTermination = { _ in
                saves.cancel()
                imports.cancel()
            }
        }
    }

    /// Cards with no art on TCGdex, such as recent basic Energy, are left out.
    private func imageBaseURLs(for cardIDs: Set<String>) throws -> [String: URL] {
        let ids = Array(cardIDs)
        let cards = try context.fetch(FetchDescriptor<CatalogCard>(predicate: #Predicate { ids.contains($0.cardID) }))
        return Dictionary(cards.compactMap { card in card.imageBaseURL.map { (card.cardID, $0) } }, uniquingKeysWith: { first, _ in first })
    }
}
