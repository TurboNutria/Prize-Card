import Foundation

/// A tournament or testing session in progress, where the watch's matches can go.
nonisolated struct WatchEvent: Codable, Hashable, Sendable, Identifiable {
    let id: UUID
    var kind: WatchEventKind
    var name: String
    var date: Date
    /// The event's deck; one without a deck isn't sent.
    var deckID: UUID
    var record: WinLossRecord
    /// The number the next round takes; nil for testing.
    var nextRound: Int?
}
