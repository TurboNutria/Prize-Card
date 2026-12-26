import Foundation
import SwiftUI
import Testing
@testable import Deckmaster

struct ReviewPromptTests {
    private let defaults = UserDefaults(suiteName: UUID().uuidString)!
    private let firstUse = Date(timeIntervalSince1970: 1_800_000_000)

    private func storage(version: String? = "1.0") -> ReviewPromptStorage {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .gmt
        return ReviewPromptStorage(defaults: defaults, version: version, calendar: calendar)
    }

    private func day(_ offset: Double) -> Date {
        firstUse.addingTimeInterval(.days(offset))
    }

    private func eligibleManager() -> ReviewPromptManager {
        let store = storage()
        store.recordFirstUse(at: firstUse)
        let manager = ReviewPromptManager(storage: store)
        for offset in [0.0, 1, 7] { manager.completedTask(at: day(offset)) }
        return manager
    }

    @Test func repeatedCompletionsOnOneDayCountOnceAcrossLaunches() {
        storage().recordFirstUse(at: firstUse)
        for offset in [0.0, 0, 7, 7, 7] {
            let manager = ReviewPromptManager(storage: storage())
            manager.completedTask(at: day(offset))
            #expect(manager.pending == nil)
        }
        let manager = ReviewPromptManager(storage: storage())
        manager.completedTask(at: day(8))
        #expect(manager.pending != nil)
    }

    @Test func requiresAFullWeekAndANewCompletionRatherThanALaunch() {
        let store = storage()
        store.recordFirstUse(at: firstUse)
        let manager = ReviewPromptManager(storage: store)
        manager.completedTask(at: day(1))
        manager.completedTask(at: day(2))
        manager.completedTask(at: day(7).addingTimeInterval(-1))
        #expect(manager.pending == nil)
        store.recordFirstUse(at: day(7))
        #expect(manager.pending == nil)
        manager.completedTask(at: day(7))
        #expect(manager.pending != nil)
    }

    @Test func aCancelledOrReplacedOpportunityCannotAskOrConsumeTheLimit() throws {
        let manager = eligibleManager()
        let first = try #require(manager.pending)
        manager.cancel()
        manager.requestIfReady(first, at: day(7)) { Issue.record("Asked after leaving the result") }
        manager.completedTask(at: day(8))
        let second = try #require(manager.pending)
        manager.completedTask(at: day(8))
        manager.requestIfReady(second, at: day(8)) { Issue.record("Used an old timer") }
        #expect(manager.pending != nil)
        #expect(storage().isEligible(at: day(8)))
    }

    @Test func anAttemptCountsEvenWhenStoreKitShowsNothing() throws {
        let manager = eligibleManager()
        let id = try #require(manager.pending)
        var requests = 0
        manager.requestIfReady(id, at: day(7)) { requests += 1 }
        manager.requestIfReady(id, at: day(7)) { requests += 1 }
        #expect(requests == 1)
        #expect(manager.pending == nil)
        #expect(!storage().isEligible(at: day(500)))
        let update = storage(version: "1.1")
        #expect(!update.isEligible(at: day(187).addingTimeInterval(-1)))
        #expect(update.isEligible(at: day(187)))
        #expect(!storage(version: nil).isEligible(at: day(187)))
        update.recordRequest(at: day(187))
        #expect(!storage().isEligible(at: day(400)), "Returning to an older version must not ask again")
    }

    @Test func openingAndClosingAnotherSheetDropsTheOpportunity() async throws {
        let manager = eligibleManager()
        #expect(manager.pending != nil)
        let screen = try HostedView(SheetProbe().environment(manager))
        // The probe changes presentation state after its initial render.
        #expect(try await screen.turns([255, 255, 255], at: CGPoint(x: 10, y: 10)))
        #expect(manager.pending == nil)
        #expect(storage().isEligible(at: day(7)))
    }

    private struct SheetProbe: View {
        @Environment(ReviewPromptManager.self) private var manager: ReviewPromptManager?
        @State private var isPresenting = false
        @State private var didClose = false

        var body: some View {
            (didClose ? Color.white : Color.black)
                .cancelPendingReview(when: isPresenting)
                .onAppear { isPresenting = true }
                .onChange(of: manager?.pending) {
                    isPresenting = false
                    didClose = true
                }
        }
    }

    @Test func aManualReviewOrAnotherWindowPreventsAPendingRequest() throws {
        let manager = eligibleManager()
        let id = try #require(manager.pending)
        storage().recordRequest(at: day(7))
        manager.requestIfReady(id, at: day(7)) { Issue.record("Asked twice") }
        #expect(manager.pending == nil)
    }
}
