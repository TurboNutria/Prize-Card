/// An opponent's archetype as the watch lists it.
nonisolated struct WatchArchetype: Codable, Hashable, Sendable, Identifiable {
    /// A Limitless or custom archetype id.
    let id: String
    var name: String
}
