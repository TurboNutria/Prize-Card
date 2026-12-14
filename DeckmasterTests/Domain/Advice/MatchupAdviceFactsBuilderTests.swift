import Foundation
import Testing
@testable import Deckmaster

struct MatchupAdviceFactsBuilderTests {
    @Test func picksTheHardestBelowEvenAndTheBestAboveIt() {
        let stats = stats(matchups: [
            matchup("Gardevoir", WinLossRecord(wins: 1, losses: 5)),
            matchup("Charizard", WinLossRecord(wins: 6, losses: 1)),
            matchup("Raging Bolt", WinLossRecord(wins: 2, losses: 3)),
            matchup("Lost Box", WinLossRecord(wins: 0, losses: 2), showsWinRate: false),
        ])

        let facts = build(stats)

        #expect(facts.hardest.map(\.name) == ["Gardevoir", "Raging Bolt"])
        #expect(facts.best?.name == "Charizard")
        #expect(facts.isEnough)
    }

    @Test func withoutEnoughMatchesThereIsNoAdvice() {
        let facts = build(stats(matchups: [matchup("Gardevoir", WinLossRecord(wins: 1, losses: 2), showsWinRate: false)]))
        #expect(!facts.isEnough)
    }

    @Test func onlyGoodMatchupsStillGiveTheBest() {
        let facts = build(stats(matchups: [matchup("Charizard", WinLossRecord(wins: 3, losses: 2))]))
        #expect(facts.hardest.isEmpty)
        #expect(facts.best?.name == "Charizard")
        #expect(facts.isEnough)
    }

    @Test func techsAreCardsSomeListsPlayAndTheDeckDoesNot() {
        // 10 lists: Iono in all (a staple), Tech A in 5, Tech B in 3, Tech C in 1, Played in 5.
        let lists = (1...10).map { index in
            DeckList(entries: [
                entry("Iono"),
                index <= 5 ? entry("Tech A") : nil,
                index <= 3 ? entry("Tech B") : nil,
                index <= 1 ? entry("Tech C") : nil,
                index <= 5 ? entry("Played") : nil,
            ].compactMap(\.self))
        }

        let techs = MatchupAdviceFactsBuilder.techCandidates(deckCardNames: ["PLAYED"], lists: lists)

        #expect(techs.map(\.name) == ["Tech A", "Tech B"])
        #expect(techs.first?.listsPlaying == 5)
        #expect(techs.first?.listCount == 10)
    }

    @Test func techsUseTheMostCommonPrintingButCountEachListOnce() {
        let lists = ["1 Iono PAL 185\n1 Iono PAL 269", "2 Iono PAL 185", "1 Other", "1 Other"]
            .map { PTCGLCodec.decode($0).list }
        let techs = MatchupAdviceFactsBuilder.techCandidates(deckCardNames: [], lists: lists)
        let iono = techs.first { $0.name == "Iono" }
        #expect(iono?.listsPlaying == 2)
        #expect(iono?.reference == PrintingReference(setCode: "PAL", number: "185"))
    }

    @Test func tooFewListsGiveNoTechs() {
        let lists = (1...2).map { _ in DeckList(entries: [entry("Tech A")]) }
        #expect(MatchupAdviceFactsBuilder.techCandidates(deckCardNames: [], lists: lists).isEmpty)
    }

    // MARK: Helpers

    private func build(_ stats: DeckStats) -> MatchupAdviceFacts {
        MatchupAdviceFactsBuilder.facts(deckName: "Dragapult", archetypeName: "Dragapult", stats: stats, deckCardNames: [], communityLists: [])
    }

    private func stats(matchups: [DeckStats.Matchup]) -> DeckStats {
        DeckStats(
            record: matchups.reduce(WinLossRecord()) { $0 + $1.record },
            trend: [],
            goingFirst: WinLossRecord(wins: 4, losses: 1),
            goingSecond: WinLossRecord(wins: 2, losses: 4),
            matchups: matchups,
            recentResults: [.win, .loss, .win],
            lastPlayedAt: nil
        )
    }

    private func matchup(_ name: String, _ record: WinLossRecord, showsWinRate: Bool = true) -> DeckStats.Matchup {
        DeckStats.Matchup(archetypeID: name.lowercased(), name: name, record: record, showsWinRate: showsWinRate)
    }

    private func entry(_ name: String) -> DeckListEntry {
        DeckListEntry(count: 1, name: name, reference: nil, section: .trainer)
    }
}
