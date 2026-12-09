import OSLog

/// Keeps the watch's snapshot and deck thumbnails up to date. Sends only
/// what changed: most saves, such as each set of a catalog download, leave
/// the snapshot as it was.
struct SyncWatchUseCase {
    private enum Constants {
        /// Edits and iCloud imports come in bursts; waiting lets one pass cover a whole burst.
        static let settleDelay = Duration.seconds(2)
    }

    private let reader: any WatchReading
    private let link: any WatchLinking
    private let images: any ImageCaching
    private let settleDelay: Duration

    init(reader: any WatchReading, link: any WatchLinking, images: any ImageCaching, settleDelay: Duration? = nil) {
        self.reader = reader
        self.link = link
        self.images = images
        self.settleDelay = settleDelay ?? Constants.settleDelay
    }

    /// The current snapshot, sent if it changed. Nil when there's no watch
    /// app to send it to, or the stores can't be read. Answering the watch,
    /// it's built anyway: the watch asking proves its app is there, even when
    /// WatchConnectivity hasn't caught up with the install yet.
    @discardableResult
    func execute(answeringWatch: Bool = false) async -> WatchSnapshot? {
        guard link.canSend || answeringWatch else { return nil }
        let snapshot: WatchSnapshot
        do {
            snapshot = WatchSnapshotBuilder.snapshot(from: try await reader.snapshotSource())
        } catch {
            Logger.watch.error("Reading the watch's snapshot failed: \(String(describing: error), privacy: .public)")
            return nil
        }
        guard link.canSend else { return snapshot }
        if snapshot != link.lastSentSnapshot {
            do {
                try link.send(snapshot)
            } catch {
                Logger.watch.error("Sending the watch's snapshot failed: \(String(describing: error), privacy: .public)")
            }
        }
        await sendThumbnails(for: snapshot)
        return snapshot
    }

    /// Runs once, then again after each round of changes, until cancelled.
    func watch() async {
        await execute()
        for await _ in reader.changes() {
            try? await Task.sleep(for: settleDelay)
            guard !Task.isCancelled else { return }
            await execute()
        }
    }

    /// The hero cards' art is kept on disk, so this rarely needs the network.
    /// A card whose art can't be had now is tried again on the next pass.
    private func sendThumbnails(for snapshot: WatchSnapshot) async {
        let missing = Set(snapshot.decks.compactMap(\.heroCardID)).subtracting(link.sentThumbnailCardIDs)
        guard !missing.isEmpty else { return }
        let urls: [String: URL]
        do {
            urls = try await reader.imageBaseURLs(cardIDs: missing)
        } catch {
            Logger.watch.error("Reading the hero cards' art failed: \(String(describing: error), privacy: .public)")
            return
        }
        for (cardID, base) in urls {
            guard let card = try? await images.image(for: TCGdexAssets.cardImage(base, quality: .high)).bitmap,
                  let thumbnail = DeckThumbnail.jpeg(from: card) else { continue }
            do {
                try link.send(thumbnail: thumbnail, cardID: cardID)
                link.sentThumbnailCardIDs.insert(cardID)
            } catch {
                Logger.watch.error("Sending a thumbnail failed: \(String(describing: error), privacy: .public)")
            }
        }
    }
}
