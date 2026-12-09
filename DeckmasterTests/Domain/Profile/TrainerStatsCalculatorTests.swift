import Foundation
import Testing
@testable import Deckmaster

struct TrainerStatsCalculatorTests {
    private let start = Date(timeIntervalSinceReferenceDate: 0)

    private func match(_ day: Int, _ result: MatchResult, vs archetype: String? = nil, kind: MatchKind = .casual) -> MatchSummary {
        MatchSummary(
            date: start.addingTimeInterval(.days(Double(day))),
            result: result,
            opponentArchetypeID: archetype.map { "id-\($0)" },
            opponentArchetypeName: archetype,
            kind: kind
        )
    }

    private func stamp(
        _ day: Int,
        _ category: TournamentCategory = .leagueChallenge,
        city: String? = nil,
        placing: Int? = nil,
        players: Int? = nil,
        isFinished: Bool = true
    ) -> TournamentStamp {
        TournamentStamp(
            name: "Event \(day)",
            date: start.addingTimeInterval(.days(Double(day))),
            category: category,
            city: city,
            placing: placing,
            playerCount: players,
            isFinished: isFinished
        )
    }

    @Test func nothingPlayedIsAllZero() {
        let stats = TrainerStatsCalculator.stats(matches: [], stamps: [])
        #expect(stats.record.total == 0)
        #expect(stats.mostFaced == nil)
        #expect(stats.bestFinish == nil)
        #expect(stats.byCategory.isEmpty)
        #expect(stats.cityCount == 0)
    }

    @Test func testingMatchesStayOutOfTheRecord() {
        let stats = TrainerStatsCalculator.stats(
            matches: [match(1, .win), match(2, .loss, kind: .tournament), match(3, .win, kind: .testing)],
            stamps: []
        )
        #expect(stats.record == WinLossRecord(wins: 1, losses: 1))
        #expect(stats.recentResults == [.win, .loss])
    }

    @Test func mostFacedSkipsUnnotedOpponents() {
        let matches = (0..<4).map { match($0, .win) } + [match(5, .loss, vs: "Gardevoir"), match(6, .win, vs: "Gardevoir"), match(7, .win, vs: "Lugia")]
        let stats = TrainerStatsCalculator.stats(matches: matches, stamps: [])
        #expect(stats.mostFaced?.name == "Gardevoir")
        #expect(stats.mostFaced?.record.total == 2)
    }

    @Test func bestAndWorstMatchupsNeedEnoughMatches() {
        let charizard = (0..<5).map { match($0, $0 < 4 ? .win : .loss, vs: "Charizard") }
        let lostBox = (10..<15).map { match($0, $0 < 11 ? .win : .loss, vs: "Lost Box") }
        let fewGames = [match(20, .win, vs: "Lugia")]

        let stats = TrainerStatsCalculator.stats(matches: charizard + lostBox + fewGames, stamps: [])
        #expect(stats.bestMatchup?.name == "Charizard")
        #expect(stats.worstMatchup?.name == "Lost Box")
    }

    @Test func oneRatedMatchupIsBestButNotAlsoWorst() {
        let stats = TrainerStatsCalculator.stats(matches: (0..<5).map { match($0, .win, vs: "Charizard") }, stamps: [])
        #expect(stats.bestMatchup?.name == "Charizard")
        #expect(stats.worstMatchup == nil)
    }

    @Test func stampsAreNewestFirst() {
        let stats = TrainerStatsCalculator.stats(matches: [], stamps: [stamp(1), stamp(3), stamp(2)])
        #expect(stats.stamps.map(\.name) == ["Event 3", "Event 2", "Event 1"])
    }

    @Test func theBestFinishIsTheLowestPlacingAndATieGoesToTheBiggerEvent() {
        let stats = TrainerStatsCalculator.stats(matches: [], stamps: [
            stamp(1, placing: 2, players: 64),
            stamp(2, .leagueCup, placing: 1, players: 12),
            stamp(3, placing: 1, players: 30),
            stamp(4, placing: 1, players: 100, isFinished: false),
            stamp(5),
        ])
        #expect(stats.bestFinish?.name == "Event 3")
    }

    @Test func categoriesFollowTheirOrderAndCitiesCountOnce() {
        let stats = TrainerStatsCalculator.stats(matches: [], stamps: [
            stamp(1, .regional, city: "Madrid"),
            stamp(2, .leagueChallenge, city: "madrid "),
            stamp(3, .leagueChallenge, city: "Lille"),
            stamp(4, .online),
        ])
        #expect(stats.byCategory == [
            TrainerStats.CategoryCount(category: .leagueChallenge, count: 2),
            TrainerStats.CategoryCount(category: .regional, count: 1),
            TrainerStats.CategoryCount(category: .online, count: 1),
        ])
        #expect(stats.cityCount == 2)
    }

    @Test func decksAreCountedByStateAndFormat() {
        let stats = TrainerStatsCalculator.stats(matches: [], stamps: [], decks: [
            .init(format: .standard, isArchived: false),
            .init(format: .standard, isArchived: false),
            .init(format: .expanded, isArchived: false),
            .init(format: .expanded, isArchived: true),
        ])
        #expect(stats.decks.active == 3)
        #expect(stats.decks.archived == 1)
        #expect(stats.decks.byFormat.map(\.format) == [.standard, .expanded])
    }

    @Test func theCollectionCountsPrintingsCopiesAndCompleteSets() {
        func owned(_ setID: String, _ number: String, _ quantity: Int) -> TrainerStatsCalculator.OwnedEntry {
            let cardID = "\(setID)-\(number)"
            return .init(
                cardID: cardID,
                quantity: quantity,
                progress: SetProgress.Entry(cardID: cardID, setID: setID, number: number, addedAt: start)
            )
        }
        let collection = TrainerStatsCalculator.collection(
            owned: [owned("a", "1", 2), owned("a", "1", 1), owned("a", "2", 1), owned("b", "1", 4), owned("b", "2", 0)],
            officialCounts: ["a": 2, "b": 2],
            binderCount: 3
        )
        #expect(collection.uniqueCards == 3)
        #expect(collection.copies == 8)
        #expect(collection.completeSets == 1)
        #expect(collection.binders == 3)
    }
}
