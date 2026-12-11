import Foundation
import Observation

/// The one way the card index is downloaded or refreshed, so two windows,
/// the launch check and Settings never index at the same time.
///
/// It remembers when the index was last complete, in user defaults: if the
/// catalog store is lost, the launch check downloads it again and resets the date.
@Observable
final class CatalogUpdater {
    nonisolated enum Constants {
        /// New sets come out every few months; a weekly check is plenty.
        static let maxAge: TimeInterval = .days(7)
        static let lastUpdatedKey = "catalog.lastUpdated"
    }

    private(set) var state = CatalogRefreshState.idle
    private(set) var lastUpdated: Date?

    private let indexer: any CatalogIndexing
    private let defaults: UserDefaults
    private let now: () -> Date
    private var running: Task<Void, any Error>?

    init(indexer: any CatalogIndexing, defaults: UserDefaults = .standard, now: @escaping () -> Date = Date.init) {
        self.indexer = indexer
        self.defaults = defaults
        self.now = now
        self.lastUpdated = defaults.object(forKey: Constants.lastUpdatedKey) as? Date
    }

    var isStale: Bool {
        guard let lastUpdated else { return true }
        return now().timeIntervalSince(lastUpdated) > Constants.maxAge
    }

    /// For Settings and the launch check: errors end up in `state`.
    func update() async {
        try? await join(onProgress: { _ in })
    }

    func updateIfStale() async {
        guard isStale else { return }
        await update()
    }

    func cancel() {
        running?.cancel()
    }

    /// Joins a refresh already running instead of starting a second one;
    /// the progress then reaches `state` only.
    func join(onProgress: @escaping @Sendable (CatalogIndexProgress) async -> Void) async throws {
        let task = running ?? start(onProgress: onProgress)
        try await task.value
    }

    private func start(onProgress: @escaping @Sendable (CatalogIndexProgress) async -> Void) -> Task<Void, any Error> {
        state = .updating(fraction: 0)
        let task = Task {
            defer { running = nil }
            do {
                try await indexer.indexCatalog { @MainActor progress in
                    self.state = .updating(fraction: progress.fraction)
                    await onProgress(progress)
                }
                let date = now()
                lastUpdated = date
                defaults.set(date, forKey: Constants.lastUpdatedKey)
                state = .idle
            } catch {
                state = Task.isCancelled ? .idle : .failed(userMessage(for: error))
                throw error
            }
        }
        running = task
        return task
    }
}

/// Onboarding downloads through the updater too, so its run also counts as the last update.
extension CatalogUpdater: CatalogIndexing {
    nonisolated func indexCatalog(onProgress: @escaping @Sendable (CatalogIndexProgress) async -> Void) async throws {
        try await join(onProgress: onProgress)
    }
}
