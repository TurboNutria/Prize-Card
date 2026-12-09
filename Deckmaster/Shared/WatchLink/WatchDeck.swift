import Foundation

/// A deck the watch can log matches with.
nonisolated struct WatchDeck: Codable, Hashable, Sendable, Identifiable {
    let id: UUID
    var name: String
    /// A `GameFormat` raw value, which picks the format's archetypes.
    var format: String
    /// Testing matches stay out, as on the deck page.
    var record: WinLossRecord
    var isFavorite: Bool
    var lastPlayedAt: Date?
    /// Its thumbnail arrives apart, as a file named by this id.
    var heroCardID: String?
    /// The record against each archetype it has played, by archetype id. Testing stays out.
    var matchups: [String: WinLossRecord]
}
