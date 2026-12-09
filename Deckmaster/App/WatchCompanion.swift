#if os(iOS)
import OSLog

/// Serves the watch app from the iPhone: keeps its snapshot current and
/// saves the matches it logs. Lives as long as the app, without any window,
/// because a message from the watch can launch the app in the background.
final class WatchCompanion: WatchLinkHandling {
    private let stores: AppStores
    private let link: PhoneWatchLink
    private let inbox: WatchInbox
    private var watching: Task<Void, Never>?

    init(stores: AppStores, link: PhoneWatchLink = PhoneWatchLink(), inbox: WatchInbox = WatchInbox()) {
        self.stores = stores
        self.link = link
        self.inbox = inbox
        link.handler = self
        link.activate()
    }

    /// From here on, the snapshot follows every change while the app runs.
    func watchLinkBecameReady() async {
        guard let dependencies = stores.dependencies, link.canSend else { return }
        saveInbox(with: dependencies)
        if watching == nil {
            let sync = sync(with: dependencies)
            watching = Task { await sync.watch() }
        } else {
            await sync(with: dependencies).execute()
        }
    }

    /// Kept on disk first, so a store that won't open loses nothing.
    func watchLogged(_ match: WatchLoggedMatch) async -> (kept: Bool, snapshot: WatchSnapshot?) {
        do {
            try inbox.add(match)
        } catch {
            Logger.watch.error("Keeping a match from the watch failed: \(String(describing: error), privacy: .public)")
            return (false, nil)
        }
        guard let dependencies = stores.dependencies else { return (true, nil) }
        saveInbox(with: dependencies)
        return (true, await sync(with: dependencies).execute(answeringWatch: true))
    }

    func watchAskedForSnapshot(having thumbnailCardIDs: Set<String>) async -> WatchSnapshot? {
        guard let dependencies = stores.dependencies else { return nil }
        link.sentThumbnailCardIDs = thumbnailCardIDs
        return await sync(with: dependencies).execute(answeringWatch: true)
    }

    /// A match that fails stays in the inbox for the next try.
    private func saveInbox(with dependencies: AppDependencies) {
        let receive = ReceiveWatchMatchUseCase(play: dependencies.play)
        for match in inbox.pending() {
            do {
                if case .saved(_, let relocations) = try receive.execute(match), !relocations.isEmpty {
                    Logger.watch.info("A match from the watch went casual: \(String(describing: relocations), privacy: .public)")
                }
                inbox.remove(match.id)
            } catch {
                Logger.watch.error("Saving a match from the watch failed: \(String(describing: error), privacy: .public)")
            }
        }
    }

    private func sync(with dependencies: AppDependencies) -> SyncWatchUseCase {
        SyncWatchUseCase(reader: dependencies.watchReader, link: link, images: dependencies.images)
    }
}
#endif
