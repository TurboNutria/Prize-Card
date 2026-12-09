import Foundation
import Observation

/// Everything the watch shows and logs: the iPhone's latest snapshot, the
/// matches on their way to it, and the deck thumbnails. Kept on disk, so the
/// watch works the same with the iPhone out of reach.
@Observable
final class WatchSession {
    private let storage: WatchStorage
    private let connection: WatchConnection
    private(set) var snapshot: WatchSnapshot?
    private(set) var outbox: WatchOutbox
    private(set) var thumbnailCardIDs: Set<String>
    @ObservationIgnored private var sendTask: Task<Void, Never>?
    @ObservationIgnored private var isSending = false

    init(storage: WatchStorage = WatchStorage()) {
        self.storage = storage
        self.connection = WatchConnection(storage: storage)
        snapshot = storage.loadSnapshot()
        outbox = storage.loadOutbox()
        thumbnailCardIDs = storage.thumbnailCardIDs()
        connection.receiver = self
        connection.activate()
        scheduleSending()
    }

    /// What screens show: the snapshot, with the watch's own matches counted.
    var current: WatchSnapshot? {
        snapshot?.counting(outbox.matches)
    }

    /// Held for the Undo window, then sent.
    func log(_ match: WatchLoggedMatch) {
        outbox.hold(match, now: .now)
        storage.save(outbox)
        scheduleSending()
    }

    @discardableResult
    func undo(_ matchID: UUID) -> Bool {
        guard outbox.undo(matchID) else { return false }
        storage.save(outbox)
        scheduleSending()
        return true
    }

    /// Sends what's due, then asks for a fresh snapshot.
    func refresh() async {
        await sendDue()
        if let snapshot = await connection.requestSnapshot(having: thumbnailCardIDs) {
            receive(snapshot)
        }
    }

    func thumbnailURL(for cardID: String?) -> URL? {
        guard let cardID, thumbnailCardIDs.contains(cardID) else { return nil }
        return storage.thumbnailURL(for: cardID)
    }

    /// In the order they were played. One pass at a time: a second would send the same matches.
    private func sendDue() async {
        guard !isSending else { return }
        isSending = true
        defer { isSending = false }
        for match in outbox.due(now: .now) {
            let reply = await connection.send(match)
            outbox.markSent(match.id)
            storage.save(outbox)
            if let reply { receive(reply) }
        }
        scheduleSending()
    }

    /// Wakes when the next held match runs out of Undo.
    private func scheduleSending() {
        sendTask?.cancel()
        guard let due = outbox.nextDue else { return }
        sendTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(max(due.timeIntervalSinceNow, 0)))
            guard !Task.isCancelled else { return }
            await self?.sendDue()
        }
    }
}

extension WatchSession: WatchConnectionReceiving {
    func receive(_ snapshot: WatchSnapshot) {
        self.snapshot = snapshot
        outbox.confirm(by: snapshot, now: .now)
        storage.save(snapshot)
        storage.save(outbox)
    }

    func receiveThumbnail(cardID: String) {
        thumbnailCardIDs.insert(cardID)
    }

    func connectionBecameReady() async {
        await refresh()
    }
}
