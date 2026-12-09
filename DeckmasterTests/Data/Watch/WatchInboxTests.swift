import Foundation
import Testing
@testable import Deckmaster

struct WatchInboxTests {
    private let folder = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString, directoryHint: .isDirectory)
    private let day = Date(timeIntervalSince1970: 1_800_000_000)

    @Test func matchesWaitInTheOrderTheyWerePlayed() throws {
        let inbox = WatchInbox(folder: folder)
        let later = match(at: day.addingTimeInterval(60))
        let earlier = match(at: day)

        try inbox.add(later)
        try inbox.add(earlier)

        #expect(inbox.pending() == [earlier, later])
    }

    @Test func aSavedMatchLeaves() throws {
        let inbox = WatchInbox(folder: folder)
        let sent = match(at: day)
        try inbox.add(sent)

        inbox.remove(sent.id)

        #expect(inbox.pending().isEmpty)
    }

    @Test func theSameMatchTwiceIsKeptOnce() throws {
        let inbox = WatchInbox(folder: folder)
        let sent = match(at: day)

        try inbox.add(sent)
        try inbox.add(sent)

        #expect(inbox.pending() == [sent])
    }

    @Test func anEmptyInboxHasNothing() {
        #expect(WatchInbox(folder: folder).pending().isEmpty)
    }

    private func match(at date: Date) -> WatchLoggedMatch {
        WatchLoggedMatch(id: UUID(), date: date, deckID: UUID(), deckName: "Zekrom", destination: .casual, games: [GameRecord(.win)], result: .win)
    }
}
