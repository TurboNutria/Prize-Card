import Foundation

/// What the iPhone reads for the watch, off the main thread: every deck's matches.
nonisolated protocol WatchReading: Sendable {
    func snapshotSource() async throws -> WatchSnapshotSource
    /// TCGdex image base URLs; cards with no art are left out.
    func imageBaseURLs(cardIDs: Set<String>) async throws -> [String: URL]
    /// Saves here and changes from iCloud. Changes that arrive close together may come as one element.
    func changes() -> AsyncStream<Void>
}
