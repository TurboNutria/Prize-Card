#if os(iOS)
import Foundation
import OSLog
import WatchConnectivity

/// The iPhone's end of WatchConnectivity. Snapshots go as the application
/// context, which the system keeps and delivers even while the watch is off;
/// thumbnails as files. Matches arrive as messages, which wake the app in the
/// background, or from the guaranteed queue when the iPhone wasn't reachable.
final class PhoneWatchLink: NSObject, WatchLinking {
    private enum Constants {
        static let sentThumbnailsKey = "watch.sentThumbnailCardIDs"
        static let thumbnailFolderName = "WatchThumbnails"
        static let thumbnailExtension = "jpg"
    }

    /// A WatchConnectivity reply, called back on the main actor.
    private nonisolated struct Reply: @unchecked Sendable {
        let send: ([String: Any]) -> Void
    }

    weak var handler: (any WatchLinkHandling)?
    private let session: WCSession
    private let defaults: UserDefaults

    init(session: WCSession = .default, defaults: UserDefaults = .standard) {
        self.session = session
        self.defaults = defaults
    }

    /// Set the handler first: messages can arrive as soon as this returns.
    /// iPads have no watch, so nothing happens there.
    func activate() {
        guard WCSession.isSupported() else { return }
        session.delegate = self
        session.activate()
    }

    var canSend: Bool {
        session.activationState == .activated && session.isPaired && session.isWatchAppInstalled
    }

    var lastSentSnapshot: WatchSnapshot? {
        (session.applicationContext[WatchPayload.Key.snapshot] as? Data).flatMap { WatchPayload.decode(WatchSnapshot.self, from: $0) }
    }

    var sentThumbnailCardIDs: Set<String> {
        get { Set(defaults.stringArray(forKey: Constants.sentThumbnailsKey) ?? []) }
        set { defaults.set(newValue.sorted(), forKey: Constants.sentThumbnailsKey) }
    }

    func send(_ snapshot: WatchSnapshot) throws {
        try session.updateApplicationContext([WatchPayload.Key.snapshot: try WatchPayload.encode(snapshot)])
    }

    /// The file stays in Caches: the system reads it until the transfer ends.
    func send(thumbnail: Data, cardID: String) throws {
        let folder = URL.cachesDirectory.appending(path: Constants.thumbnailFolderName, directoryHint: .isDirectory)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let file = folder.appending(path: cardID).appendingPathExtension(Constants.thumbnailExtension)
        try thumbnail.write(to: file, options: .atomic)
        session.transferFile(file, metadata: [WatchPayload.Key.cardID: cardID])
    }

    private func received(matchData: Data) async -> [String: Any] {
        guard let match = WatchPayload.decode(WatchLoggedMatch.self, from: matchData) else {
            Logger.watch.error("A match from the watch couldn't be read")
            return [:]
        }
        guard let handler else { return [:] }
        let (kept, snapshot) = await handler.watchLogged(match)
        var payload = Self.payload(snapshot)
        payload[WatchPayload.Key.received] = kept
        return payload
    }

    private static func payload(_ snapshot: WatchSnapshot?) -> [String: Any] {
        guard let data = snapshot.flatMap({ try? WatchPayload.encode($0) }) else { return [:] }
        return [WatchPayload.Key.snapshot: data]
    }
}

extension PhoneWatchLink: WCSessionDelegate {
    nonisolated func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: (any Error)?) {
        if let error {
            Logger.watch.error("The watch link didn't open: \(String(describing: error), privacy: .public)")
        }
        Task { @MainActor in await self.handler?.watchLinkBecameReady() }
    }

    nonisolated func sessionDidBecomeInactive(_ session: WCSession) {}

    /// After switching to another watch: open the link again, for the new one.
    nonisolated func sessionDidDeactivate(_ session: WCSession) {
        session.activate()
    }

    nonisolated func sessionWatchStateDidChange(_ session: WCSession) {
        let isInstalled = session.isWatchAppInstalled
        Task { @MainActor in
            // A reinstalled watch app starts with no thumbnails.
            if !isInstalled { self.sentThumbnailCardIDs = [] }
            await self.handler?.watchLinkBecameReady()
        }
    }

    nonisolated func session(_ session: WCSession, didReceiveMessage message: [String: Any], replyHandler: @escaping ([String: Any]) -> Void) {
        let reply = Reply(send: replyHandler)
        if let data = message[WatchPayload.Key.match] as? Data {
            Task { @MainActor in reply.send(await self.received(matchData: data)) }
        } else if message[WatchPayload.Key.snapshotRequest] != nil {
            let having = Set(message[WatchPayload.Key.thumbnailCardIDs] as? [String] ?? [])
            Task { @MainActor in
                let snapshot = await self.handler?.watchAskedForSnapshot(having: having)
                reply.send(Self.payload(snapshot))
            }
        } else {
            replyHandler([:])
        }
    }

    nonisolated func session(_ session: WCSession, didReceiveUserInfo userInfo: [String: Any] = [:]) {
        guard let data = userInfo[WatchPayload.Key.match] as? Data else { return }
        Task { @MainActor in _ = await self.received(matchData: data) }
    }

    /// A thumbnail that didn't make it is sent again on the next pass.
    nonisolated func session(_ session: WCSession, didFinish fileTransfer: WCSessionFileTransfer, error: (any Error)?) {
        guard let error, let cardID = fileTransfer.file.metadata?[WatchPayload.Key.cardID] as? String else { return }
        Logger.watch.error("A thumbnail didn't reach the watch: \(String(describing: error), privacy: .public)")
        Task { @MainActor in self.sentThumbnailCardIDs.remove(cardID) }
    }
}
#endif
