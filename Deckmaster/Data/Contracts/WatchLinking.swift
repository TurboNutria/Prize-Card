import Foundation

/// The iPhone's end of the link to the watch app.
protocol WatchLinking: AnyObject {
    /// Paired, with the watch app installed: nothing is sent otherwise.
    var canSend: Bool { get }
    /// The last snapshot handed over. The system keeps it across launches.
    var lastSentSnapshot: WatchSnapshot? { get }
    /// The hero cards whose thumbnails were sent, kept across launches.
    /// The watch corrects it with what it really has when it asks for a snapshot.
    var sentThumbnailCardIDs: Set<String> { get set }

    /// Replaces the snapshot the watch reads, even while it's off.
    func send(_ snapshot: WatchSnapshot) throws
    /// Queued as a file, which the system delivers when it can.
    func send(thumbnail: Data, cardID: String) throws
}
