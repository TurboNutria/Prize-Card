import Foundation

/// A deck and its matches, as read for the watch.
nonisolated struct WatchDeckSource: Hashable, Sendable {
    let id: UUID
    let name: String
    let format: GameFormat
    let isFavorite: Bool
    let lastPlayedAt: Date?
    let heroCardID: String?
    /// Every version's, testing included.
    let matches: [MatchSummary]
}
