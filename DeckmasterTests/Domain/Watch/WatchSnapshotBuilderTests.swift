import Foundation
import Testing
@testable import Deckmaster

struct WatchSnapshotBuilderTests {
    private let day = Date(timeIntervalSince1970: 1_800_000_000)

    @Test func favoritesComeFirstThenTheLatestPlayedThenByName() {
        let source = WatchSnapshotSource(decks: [
            deck("Zekrom", playedAt: day),
            deck("Lucario", playedAt: day.addingTimeInterval(60)),
            deck("Never played B"),
            deck("Never played A"),
            deck("Favorite", isFavorite: true),
        ])

        #expect(WatchSnapshotBuilder.snapshot(from: source).decks.map(\.name) == [
            "Favorite", "Lucario", "Zekrom", "Never played A", "Never played B",
        ])
    }

    @Test func recordsAndMatchupsLeaveTestingOut() {
        let source = WatchSnapshotSource(decks: [deck("Zekrom", matches: [
            match(.win, against: "gardevoir"),
            match(.loss, against: "gardevoir"),
            match(.win, against: "charizard", kind: .tournament),
            match(.win),
            match(.loss, against: "gardevoir", kind: .testing),
        ])])

        let deck = WatchSnapshotBuilder.snapshot(from: source).decks[0]

        #expect(deck.record == WinLossRecord(wins: 3, losses: 1))
        #expect(deck.matchups == [
            "gardevoir": WinLossRecord(wins: 1, losses: 1),
            "charizard": WinLossRecord(wins: 1),
        ])
    }

    @Test func eventsNeedASentDeckAndATournamentKnowsItsNextRound() {
        let zekrom = deck("Zekrom")
        let cup = UUID()
        let session = UUID()
        let source = WatchSnapshotSource(
            decks: [zekrom],
            events: [
                WatchEventSource(id: cup, kind: .tournament, name: "Cup", date: day, deckID: zekrom.id, results: [.win, .loss], roundNumbers: [1, 2]),
                WatchEventSource(id: session, kind: .testing, name: "Testing", date: day.addingTimeInterval(60), deckID: zekrom.id, results: [.win], roundNumbers: []),
                WatchEventSource(id: UUID(), kind: .tournament, name: "Archived deck", date: day, deckID: UUID(), results: [], roundNumbers: []),
                WatchEventSource(id: UUID(), kind: .testing, name: "No deck", date: day, deckID: nil, results: [], roundNumbers: []),
            ]
        )

        let events = WatchSnapshotBuilder.snapshot(from: source).events

        #expect(events.map(\.name) == ["Testing", "Cup"], "Newest first")
        #expect(events[1].nextRound == 3)
        #expect(events[1].record == WinLossRecord(wins: 1, losses: 1))
        #expect(events[0].nextRound == nil)
    }

    @Test func archetypesAreTrimmedAndSorted() {
        let limitless = (1...25).map { (count: Int) in ArchetypeChoice(id: "a\(count)", name: "A\(count)", playerCount: count) }
            + [ArchetypeChoice(id: "gone", name: "Gone", playerCount: 0)]
        let source = WatchSnapshotSource(
            decks: [deck("Zekrom")],
            recentOpponents: (1...7).map { ArchetypeChoice(id: "r\($0)", name: "R\($0)") },
            customArchetypes: [ArchetypeChoice(id: "custom-b", name: "b box"), ArchetypeChoice(id: "custom-a", name: "A box")],
            limitlessArchetypes: [.standard: limitless, .expanded: limitless]
        )

        let snapshot = WatchSnapshotBuilder.snapshot(from: source)

        #expect(snapshot.recentOpponents.map(\.id) == ["r1", "r2", "r3", "r4", "r5"])
        #expect(snapshot.customArchetypes.map(\.name) == ["A box", "b box"])
        #expect(snapshot.popularArchetypes.keys.sorted() == ["standard"], "Only the formats the decks play")
        #expect(snapshot.popularArchetypes["standard"]?.count == 20)
        #expect(snapshot.popularArchetypes["standard"]?.first?.id == "a25")
        #expect(snapshot.popularArchetypes["standard"]?.contains { $0.id == "gone" } == false)
    }

    private func deck(_ name: String, isFavorite: Bool = false, playedAt: Date? = nil, matches: [MatchSummary] = []) -> WatchDeckSource {
        WatchDeckSource(id: UUID(), name: name, format: .standard, isFavorite: isFavorite, lastPlayedAt: playedAt, heroCardID: nil, matches: matches)
    }

    private func match(_ result: MatchResult, against opponent: String? = nil, kind: MatchKind = .casual) -> MatchSummary {
        MatchSummary(date: day, result: result, opponentArchetypeID: opponent, opponentArchetypeName: opponent, kind: kind)
    }
}
