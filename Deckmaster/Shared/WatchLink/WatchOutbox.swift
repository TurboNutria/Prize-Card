import Foundation

/// The watch's matches on their way to the iPhone: held for a few seconds
/// so they can be undone, then sent, then kept until a snapshot from the
/// iPhone lists them. Until then the watch counts them in its records itself.
nonisolated struct WatchOutbox: Codable, Hashable, Sendable {
    nonisolated enum Constants {
        /// As the Mac's quick log gives.
        static let undoWindow: TimeInterval = 6
        /// A sent match no snapshot ever listed, say because it failed to
        /// save, stops being counted after this long.
        static let forgetAfter: TimeInterval = 7 * 24 * 60 * 60
    }

    private(set) var entries: [WatchOutboxEntry] = []

    /// Everything the iPhone's snapshot doesn't count yet, held or sent.
    var matches: [WatchLoggedMatch] {
        entries.map(\.match)
    }

    /// Sent, waiting for the iPhone to say it has them.
    var waitingCount: Int {
        entries.count { $0.isSent }
    }

    /// The soonest a held match is due, to wake up and send it then.
    var nextDue: Date? {
        entries.compactMap(\.heldUntil).min()
    }

    mutating func hold(_ match: WatchLoggedMatch, now: Date) {
        entries.append(WatchOutboxEntry(match: match, heldUntil: now.addingTimeInterval(Constants.undoWindow)))
    }

    /// False once it was sent: then it's the iPhone's to delete.
    @discardableResult
    mutating func undo(_ id: UUID) -> Bool {
        guard let index = entries.firstIndex(where: { $0.match.id == id && !$0.isSent }) else { return false }
        entries.remove(at: index)
        return true
    }

    /// Held matches whose Undo has run out, in the order they were played.
    func due(now: Date) -> [WatchLoggedMatch] {
        entries
            .filter { entry in entry.heldUntil.map { $0 <= now } ?? false }
            .map(\.match)
            .sorted { $0.date < $1.date }
    }

    mutating func markSent(_ id: UUID) {
        guard let index = entries.firstIndex(where: { $0.match.id == id }) else { return }
        entries[index].heldUntil = nil
    }

    /// Drops the sent matches the snapshot already counts, and the very old ones.
    mutating func confirm(by snapshot: WatchSnapshot, now: Date) {
        let counted = Set(snapshot.recentMatchIDs)
        let oldest = now.addingTimeInterval(-Constants.forgetAfter)
        entries.removeAll { entry in
            entry.isSent && (counted.contains(entry.match.id) || entry.match.date < oldest)
        }
    }
}
