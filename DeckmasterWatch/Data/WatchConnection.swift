import Foundation
import OSLog
import WatchConnectivity

/// The watch's end of WatchConnectivity. Matches go as messages when the
/// iPhone is in reach, which wake its app and answer with a fresh snapshot,
/// and otherwise to the guaranteed queue, which delivers them later.
final class WatchConnection: NSObject {
    /// What the iPhone answered to a message.
    private nonisolated struct Reply: Sendable {
        let received: Bool
        let snapshot: WatchSnapshot?
    }

    weak var receiver: (any WatchConnectionReceiving)?
    private let session: WCSession
    private nonisolated let storage: WatchStorage

    init(storage: WatchStorage, session: WCSession = .default) {
        self.storage = storage
        self.session = session
    }

    /// Set the receiver first: a snapshot can arrive as soon as this returns.
    func activate() {
        session.delegate = self
        session.activate()
    }

    private var canMessage: Bool {
        session.activationState == .activated && session.isReachable
    }

    /// The iPhone's snapshot when it answered and kept the match. Otherwise
    /// the match goes to the queue, and nil comes back.
    func send(_ match: WatchLoggedMatch) async -> WatchSnapshot? {
        guard let data = try? WatchPayload.encode(match) else { return nil }
        if canMessage, let reply = await message([WatchPayload.Key.match: data]), reply.received {
            return reply.snapshot
        }
        session.transferUserInfo([WatchPayload.Key.match: data])
        return nil
    }

    /// Says which thumbnails the watch has, so the iPhone sends only the others.
    func requestSnapshot(having thumbnailCardIDs: Set<String>) async -> WatchSnapshot? {
        guard canMessage else { return nil }
        return await message([
            WatchPayload.Key.snapshotRequest: true,
            WatchPayload.Key.thumbnailCardIDs: thumbnailCardIDs.sorted(),
        ])?.snapshot
    }

    /// The handlers are `@Sendable`, so they don't take on the main actor:
    /// WatchConnectivity calls them on its own queue.
    private func message(_ message: [String: Any]) async -> Reply? {
        await withCheckedContinuation { continuation in
            session.sendMessage(message) { @Sendable reply in
                let snapshot = Self.snapshot(in: reply)
                continuation.resume(returning: Reply(received: reply[WatchPayload.Key.received] as? Bool ?? false, snapshot: snapshot))
            } errorHandler: { @Sendable error in
                Logger.watch.error("The iPhone didn't answer: \(String(describing: error), privacy: .public)")
                continuation.resume(returning: nil)
            }
        }
    }

    private nonisolated static func snapshot(in context: [String: Any]) -> WatchSnapshot? {
        (context[WatchPayload.Key.snapshot] as? Data).flatMap { WatchPayload.decode(WatchSnapshot.self, from: $0) }
    }
}

extension WatchConnection: WCSessionDelegate {
    /// The last snapshot may have arrived while the app wasn't running.
    nonisolated func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: (any Error)?) {
        if let error {
            Logger.watch.error("The link to the iPhone didn't open: \(String(describing: error), privacy: .public)")
        }
        let snapshot = Self.snapshot(in: session.receivedApplicationContext)
        Task { @MainActor in
            if let snapshot { self.receiver?.receive(snapshot) }
            await self.receiver?.connectionBecameReady()
        }
    }

    nonisolated func session(_ session: WCSession, didReceiveApplicationContext applicationContext: [String: Any]) {
        guard let snapshot = Self.snapshot(in: applicationContext) else { return }
        Task { @MainActor in self.receiver?.receive(snapshot) }
    }

    nonisolated func session(_ session: WCSession, didReceive file: WCSessionFile) {
        guard let cardID = file.metadata?[WatchPayload.Key.cardID] as? String else { return }
        do {
            try storage.storeThumbnail(at: file.fileURL, cardID: cardID)
        } catch {
            Logger.watch.error("Keeping a thumbnail failed: \(String(describing: error), privacy: .public)")
            return
        }
        Task { @MainActor in self.receiver?.receiveThumbnail(cardID: cardID) }
    }

    nonisolated func sessionReachabilityDidChange(_ session: WCSession) {
        guard session.isReachable else { return }
        Task { @MainActor in await self.receiver?.connectionBecameReady() }
    }
}
