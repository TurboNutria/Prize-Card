import Foundation
import SwiftData

/// Downloads the card index: every series, set and card, without details.
///
/// Each set is saved on its own as soon as it arrives, so an interrupted run
/// keeps what it had and the next run only fetches sets that are missing or
/// whose card count changed.
actor CatalogIndexer: ModelActor {
    nonisolated enum Constants {
        /// The digital Pokémon TCG Pocket game, which TCGdex lists among physical sets.
        static let excludedSeriesIDs: Set<String> = ["tcgp"]
        static let maxConcurrentRequests = 6
    }

    nonisolated let modelContainer: ModelContainer
    nonisolated let modelExecutor: any ModelExecutor
    private let client: any TCGdexFetching
    private let maxConcurrentRequests: Int

    init(modelContainer: ModelContainer, client: any TCGdexFetching, maxConcurrentRequests: Int = Constants.maxConcurrentRequests) {
        self.modelContainer = modelContainer
        self.modelExecutor = QueueModelExecutor(modelContainer: modelContainer, label: String(describing: Self.self))
        self.client = client
        self.maxConcurrentRequests = maxConcurrentRequests
    }

    func indexCatalog(onProgress: @escaping @Sendable (CatalogIndexProgress) async -> Void = { _ in }) async throws {
        let client = client
        var seriesByID = try existing(CatalogSeries.self) { $0.seriesID }
        var setsByID = try existing(CatalogSet.self) { $0.setID }
        var setsToFetch: [String] = []
        var seriesIDForSet: [String: String] = [:]

        let listed = try await client.seriesList().filter { !Constants.excludedSeriesIDs.contains($0.id) }
        try await forEachConcurrently(listed.map(\.id), limit: maxConcurrentRequests) { id in
            try await client.series(id: id)
        } handle: { dto in
            let series = seriesByID[dto.id] ?? insert(CatalogSeries(seriesID: dto.id, name: dto.name)) { seriesByID[dto.id] = $0 }
            series.update(from: dto)
            for brief in dto.sets {
                seriesIDForSet[brief.id] = dto.id
                if let set = setsByID[brief.id] {
                    set.updateArt(from: brief)
                    if set.isIndexed, set.totalCardCount == brief.cardCount.total { continue }
                }
                setsToFetch.append(brief.id)
            }
        }
        try modelContext.save()

        var completed = 0
        var failed: [String] = []
        await onProgress(CatalogIndexProgress(completedSets: 0, totalSets: setsToFetch.count))
        try await forEachConcurrently(setsToFetch, limit: maxConcurrentRequests) { id in
            do {
                return (id, Result<TCGdexSet, any Error>.success(try await client.set(id: id)))
            } catch {
                // URLSession reports cancellation as URLError(.cancelled), not CancellationError.
                if Task.isCancelled { throw CancellationError() }
                return (id, Result<TCGdexSet, any Error>.failure(error))
            }
        } handle: { id, result in
            switch result {
            case .success(let dto):
                let set = setsByID[id] ?? insert(CatalogSet(setID: id, name: dto.name)) { setsByID[id] = $0 }
                try store(dto, in: set, series: seriesIDForSet[id].flatMap { seriesByID[$0] })
            case .failure:
                failed.append(id)
            }
            completed += 1
            await onProgress(CatalogIndexProgress(completedSets: completed, totalSets: setsToFetch.count))
        }

        if !failed.isEmpty {
            throw CatalogIndexError.incomplete(setIDs: failed.sorted())
        }
    }

    private func store(_ dto: TCGdexSet, in set: CatalogSet, series: CatalogSeries?) throws {
        set.update(from: dto)
        set.series = series

        let setID = dto.id
        let cards = try modelContext.fetch(FetchDescriptor<CatalogCard>(predicate: #Predicate { $0.setID == setID }))
        let cardsByID = Dictionary(cards.map { ($0.cardID, $0) }, uniquingKeysWith: { first, _ in first })
        for (index, brief) in dto.cards.enumerated() {
            let card = cardsByID[brief.id] ?? insert(
                CatalogCard(cardID: brief.id, setID: setID, localID: brief.localId, name: brief.name, sortIndex: index)
            )
            card.updateIndex(from: brief, sortIndex: index)
        }
        set.isIndexed = true
        try modelContext.save()
    }

    private func existing<Model: PersistentModel>(_ type: Model.Type, id: (Model) -> String) throws -> [String: Model] {
        let models = try modelContext.fetch(FetchDescriptor<Model>())
        return Dictionary(models.map { (id($0), $0) }, uniquingKeysWith: { first, _ in first })
    }

    private func insert<Model: PersistentModel>(_ model: Model, then register: (Model) -> Void = { _ in }) -> Model {
        modelContext.insert(model)
        register(model)
        return model
    }
}
