import CoreData
import Foundation
import SwiftData

/// Finds the trainer's own cards, and their art in the catalog, on a context
/// of its own: a pass runs after every burst of saves, catalog downloads
/// included, and would otherwise hold up the main thread each time.
actor SwiftDataKeptCardsReader: ModelActor, KeptCardsReading {
    nonisolated let modelContainer: ModelContainer
    nonisolated let modelExecutor: any ModelExecutor

    init(modelContainer: ModelContainer) {
        self.modelContainer = modelContainer
        self.modelExecutor = DefaultSerialModelExecutor(modelContext: ModelContext(modelContainer))
    }

    func keptCardArt() throws -> KeptCardArt {
        let owned = try cardIDs(FetchDescriptor<OwnedCard>(predicate: #Predicate { $0.quantity > 0 }), \.cardID)
        let inBinders = try cardIDs(FetchDescriptor<BinderCard>(), \.cardID)
        let inDecks = try cardIDs(FetchDescriptor<DeckCard>(), \.cardID)
        let covers = try modelContext.fetch(FetchDescriptor<Binder>()).flatMap(\.coverCardIDs)
        let decks = try modelContext.fetch(FetchDescriptor<Deck>())
        let avatars = try modelContext.fetch(FetchDescriptor<TrainerProfile>()).map(\.avatarCardID)
        let icons = try modelContext.fetch(FetchDescriptor<CustomArchetype>()).map(\.iconCardID)

        let featured = Set((decks.flatMap { [$0.heroCardID, $0.backgroundCardID] } + avatars + icons).compactMap { $0 })
        // Featured cards show in grids and blurred backdrops too, which use low quality.
        let all = featured.union(owned).union(inBinders).union(covers).union(inDecks)
        let urls = try imageBaseURLs(for: all)
        return KeptCardArt(
            lowQuality: Set(all.compactMap { urls[$0] }),
            highQuality: Set(featured.compactMap { urls[$0] })
        )
    }

    /// Any context's save, which covers edits and catalog updates (a card's
    /// art is only known once its set is indexed), and iCloud imports into
    /// the trainer's store. The catalog never syncs, so its imports are skipped.
    nonisolated func changes() -> AsyncStream<Void> {
        AsyncStream(bufferingPolicy: .bufferingNewest(1)) { continuation in
            let saves = Task {
                for await _ in NotificationCenter.default.notifications(named: ModelContext.didSave) {
                    continuation.yield()
                }
            }
            let imports = Task {
                for await notification in NotificationCenter.default.notifications(named: .NSPersistentStoreRemoteChange) {
                    let url = notification.userInfo?[NSPersistentStoreURLKey] as? URL
                    guard url?.deletingPathExtension().lastPathComponent == StoreFactory.userDataName else { continue }
                    continuation.yield()
                }
            }
            continuation.onTermination = { _ in
                saves.cancel()
                imports.cancel()
            }
        }
    }

    /// Only the card id is read from each row: decks keep every version's cards.
    private func cardIDs<Model: PersistentModel>(_ descriptor: FetchDescriptor<Model>, _ cardID: KeyPath<Model, String>) throws -> Set<String> {
        var descriptor = descriptor
        descriptor.propertiesToFetch = [cardID]
        return Set(try modelContext.fetch(descriptor).map { $0[keyPath: cardID] })
    }

    /// Cards with no art on TCGdex, such as recent basic Energy, are left out.
    private func imageBaseURLs(for cardIDs: Set<String>) throws -> [String: URL] {
        let ids = Array(cardIDs)
        var descriptor = FetchDescriptor<CatalogCard>(predicate: #Predicate { ids.contains($0.cardID) })
        descriptor.propertiesToFetch = [\.cardID, \.imageBaseURL]
        let cards = try modelContext.fetch(descriptor)
        return Dictionary(cards.compactMap { card in card.imageBaseURL.map { (card.cardID, $0) } }, uniquingKeysWith: { first, _ in first })
    }
}
