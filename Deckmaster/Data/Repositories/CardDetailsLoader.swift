import Foundation
import SwiftData

/// Downloads card details on demand and computes their functional key.
///
/// Owned copies and deck cards added before their details existed get the
/// key filled in here.
actor CardDetailsLoader: ModelActor {
    nonisolated enum Constants {
        /// Legality changes with each rotation, so details are refreshed after this.
        static let maxDetailsAge: TimeInterval = .days(30)
        static let maxConcurrentRequests = 6
    }

    nonisolated let modelContainer: ModelContainer
    nonisolated let modelExecutor: any ModelExecutor
    private let client: any TCGdexFetching
    private let now: @Sendable () -> Date
    private let maxConcurrentRequests: Int

    init(
        modelContainer: ModelContainer,
        client: any TCGdexFetching,
        now: @escaping @Sendable () -> Date = { .now },
        maxConcurrentRequests: Int = Constants.maxConcurrentRequests
    ) {
        self.modelContainer = modelContainer
        self.modelExecutor = QueueModelExecutor(modelContainer: modelContainer, label: String(describing: Self.self))
        self.client = client
        self.now = now
        self.maxConcurrentRequests = maxConcurrentRequests
    }

    /// Cards that are not in the index are ignored. A card that fails doesn't
    /// stop the others; the first failure is thrown once they're done.
    func loadDetails(for cardIDs: [String]) async throws {
        let client = client
        let fetchedAt = now()
        let cards = try modelContext.fetch(FetchDescriptor<CatalogCard>(predicate: #Predicate { cardIDs.contains($0.cardID) }))
        let cardsByID = Dictionary(cards.map { ($0.cardID, $0) }, uniquingKeysWith: { first, _ in first })
        let stale = cards.filter { card in
            guard let fetched = card.detailsFetchedAt else { return true }
            return fetchedAt.timeIntervalSince(fetched) > Constants.maxDetailsAge
        }

        // Copies may have been added after these details arrived.
        for card in cards where !stale.contains(where: { $0.cardID == card.cardID }) {
            try fillMissingKeys(of: card)
        }
        try modelContext.save()

        var firstFailure: (any Error)?
        try await forEachConcurrently(stale.map(\.cardID), limit: maxConcurrentRequests) { id -> Result<TCGdexCard, any Error> in
            do {
                return .success(try await client.card(id: id))
            } catch is CancellationError {
                throw CancellationError()
            } catch {
                return .failure(error)
            }
        } handle: { result in
            switch result {
            case .success(let dto):
                guard let card = cardsByID[dto.id] else { return }
                card.updateDetails(from: dto, fetchedAt: fetchedAt)
                try fillMissingKeys(of: card)
                try modelContext.save()
            case .failure(let error):
                firstFailure = firstFailure ?? error
            }
        }
        if let firstFailure { throw firstFailure }
    }

    private func fillMissingKeys(of card: CatalogCard) throws {
        guard let key = card.functionalKey else { return }
        let cardID = card.cardID
        let owned = try modelContext.fetch(FetchDescriptor<OwnedCard>(
            predicate: #Predicate { $0.cardID == cardID && $0.functionalKey == nil }
        ))
        for row in owned {
            row.functionalKey = key
        }
        // The catalog's category also replaces the section the pasted list gave,
        // and fills one an earlier edit left empty.
        let deckCards = try modelContext.fetch(FetchDescriptor<DeckCard>(
            predicate: #Predicate { $0.cardID == cardID && ($0.functionalKey == nil || $0.sectionRaw == nil) }
        ))
        for row in deckCards {
            row.functionalKey = row.functionalKey ?? key
            row.section = card.category
        }
    }
}
