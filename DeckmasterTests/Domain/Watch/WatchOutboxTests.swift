import Foundation
import Testing
@testable import Deckmaster

struct WatchOutboxTests {
    private let now = Date(timeIntervalSince1970: 1_800_000_000)

    private func match(at date: Date) -> WatchLoggedMatch {
        WatchLoggedMatch(id: UUID(), date: date, deckID: UUID(), deckName: "Zekrom", destination: .casual, games: [GameRecord(.win)], result: .win)
    }

    @Test func aMatchIsHeldForTheUndoWindow() {
        var outbox = WatchOutbox()
        let logged = match(at: now)
        outbox.hold(logged, now: now)

        #expect(outbox.due(now: now).isEmpty)
        #expect(outbox.nextDue == now.addingTimeInterval(WatchOutbox.Constants.undoWindow))
        #expect(outbox.due(now: now.addingTimeInterval(WatchOutbox.Constants.undoWindow)) == [logged])
    }

    @Test func undoWorksOnlyBeforeSending() {
        var outbox = WatchOutbox()
        let held = match(at: now)
        let sent = match(at: now)
        outbox.hold(held, now: now)
        outbox.hold(sent, now: now)
        outbox.markSent(sent.id)

        let undidHeld = outbox.undo(held.id)
        let undidSent = outbox.undo(sent.id)

        #expect(undidHeld)
        #expect(!undidSent)
        #expect(outbox.matches == [sent])
        #expect(outbox.waitingCount == 1)
        #expect(outbox.nextDue == nil)
    }

    @Test func dueMatchesGoInTheOrderTheyWerePlayed() {
        var outbox = WatchOutbox()
        let later = match(at: now)
        let earlier = match(at: now.addingTimeInterval(-60))
        outbox.hold(later, now: now)
        outbox.hold(earlier, now: now)

        #expect(outbox.due(now: now.addingTimeInterval(60)) == [earlier, later])
    }

    @Test func aSnapshotConfirmsOnlySentMatchesItLists() {
        var outbox = WatchOutbox()
        let sent = match(at: now)
        let held = match(at: now)
        let unlisted = match(at: now)
        outbox.hold(sent, now: now)
        outbox.hold(held, now: now)
        outbox.hold(unlisted, now: now)
        outbox.markSent(sent.id)
        outbox.markSent(unlisted.id)

        outbox.confirm(by: WatchSnapshot(recentMatchIDs: [sent.id, held.id]), now: now)

        #expect(outbox.matches == [held, unlisted])
    }

    @Test func aSentMatchNoSnapshotListsIsForgottenAfterAWeek() {
        var outbox = WatchOutbox()
        let old = match(at: now)
        outbox.hold(old, now: now)
        outbox.markSent(old.id)

        outbox.confirm(by: WatchSnapshot(), now: now.addingTimeInterval(WatchOutbox.Constants.forgetAfter - 1))
        #expect(outbox.matches == [old])

        outbox.confirm(by: WatchSnapshot(), now: now.addingTimeInterval(WatchOutbox.Constants.forgetAfter + 1))
        #expect(outbox.matches.isEmpty)
    }
}
