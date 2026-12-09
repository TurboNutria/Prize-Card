import Foundation

/// A match logged on the watch that the iPhone's snapshot doesn't count yet.
nonisolated struct WatchOutboxEntry: Codable, Hashable, Sendable {
    var match: WatchLoggedMatch
    /// Until then it can be undone and stays on the watch. Nil once sent.
    var heldUntil: Date?

    var isSent: Bool {
        heldUntil == nil
    }
}
