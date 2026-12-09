/// What the iPhone does with what arrives from the watch.
protocol WatchLinkHandling: AnyObject {
    /// The link opened, or the watch app was installed or removed.
    func watchLinkBecameReady() async
    /// `kept` once the match is safe on the iPhone, so the watch can forget
    /// it. The snapshot, when there is one, already counts it.
    func watchLogged(_ match: WatchLoggedMatch) async -> (kept: Bool, snapshot: WatchSnapshot?)
    /// The watch says which thumbnails it has, so only the others are sent.
    func watchAskedForSnapshot(having thumbnailCardIDs: Set<String>) async -> WatchSnapshot?
}
