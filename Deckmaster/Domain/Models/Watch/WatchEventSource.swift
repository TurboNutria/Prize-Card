import Foundation

/// An unfinished tournament or testing session, as read for the watch.
nonisolated struct WatchEventSource: Hashable, Sendable {
    let id: UUID
    let kind: WatchEventKind
    let name: String
    let date: Date
    let deckID: UUID?
    let results: [MatchResult]
    /// A tournament's rounds so far; empty for testing.
    let roundNumbers: [Int?]
}
