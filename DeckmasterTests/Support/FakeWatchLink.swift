import Foundation
@testable import Deckmaster

/// Keeps what it's sent, as the system would.
final class FakeWatchLink: WatchLinking {
    var canSend = true
    private(set) var lastSentSnapshot: WatchSnapshot?
    var sentThumbnailCardIDs: Set<String> = []
    private(set) var snapshotsSent = 0
    private(set) var thumbnails: [String: Data] = [:]

    func send(_ snapshot: WatchSnapshot) throws {
        lastSentSnapshot = snapshot
        snapshotsSent += 1
    }

    func send(thumbnail: Data, cardID: String) throws {
        thumbnails[cardID] = thumbnail
    }
}
