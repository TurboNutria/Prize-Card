import Foundation

/// What became of a match from the watch.
nonisolated enum WatchMatchReceipt: Hashable, Sendable {
    /// Saved with the watch's id. A match that couldn't go where the watch
    /// sent it says why in its notes.
    case saved(UUID, relocations: [WatchMatchRelocation])
    /// It had arrived before, by the other path.
    case alreadySaved
}
