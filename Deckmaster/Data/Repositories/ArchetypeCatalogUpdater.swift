import Foundation
import Observation

/// The one way the archetype cache is refreshed, so the launch check and
/// Settings never run it twice at once. Remembers the last complete refresh
/// in user defaults.
@Observable
final class ArchetypeCatalogUpdater {
    nonisolated enum Constants {
        /// The metagame moves week to week, not day to day.
        static let maxAge: TimeInterval = .days(7)
        static let lastUpdatedKey = "archetypes.lastUpdated"
    }

    private(set) var state = ArchetypeRefreshState.idle
    private(set) var lastUpdated: Date?

    private let indexer: any ArchetypeIndexing
    private let defaults: UserDefaults
    private let now: () -> Date
    private var running: Task<Void, Never>?

    init(indexer: any ArchetypeIndexing, defaults: UserDefaults = .standard, now: @escaping () -> Date = Date.init) {
        self.indexer = indexer
        self.defaults = defaults
        self.now = now
        self.lastUpdated = defaults.object(forKey: Constants.lastUpdatedKey) as? Date
    }

    var isStale: Bool {
        guard let lastUpdated else { return true }
        return now().timeIntervalSince(lastUpdated) > Constants.maxAge
    }

    /// Joins a refresh already running. Errors end up in `state`; the cache
    /// keeps what it had, so pickers work offline.
    func update() async {
        let task = running ?? start()
        await task.value
    }

    func updateIfStale() async {
        guard isStale else { return }
        await update()
    }

    private func start() -> Task<Void, Never> {
        state = .updating
        let task = Task {
            defer { running = nil }
            do {
                try await indexer.indexArchetypes()
                let date = now()
                lastUpdated = date
                defaults.set(date, forKey: Constants.lastUpdatedKey)
                state = .idle
            } catch {
                state = Task.isCancelled ? .idle : .failed(userMessage(for: error))
            }
        }
        running = task
        return task
    }
}
