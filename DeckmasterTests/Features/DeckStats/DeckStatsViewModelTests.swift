import Foundation
import Testing
@testable import Deckmaster

struct DeckStatsViewModelTests {
    private let advisor = FakeDeckAdvisor()
    private let viewModel: DeckStatsViewModel
    private let candidate = MatchupAdviceFacts.TechCandidate(
        name: "Iron Hands ex", listsPlaying: 4, listCount: 10,
        reference: PrintingReference(setCode: "PAR", number: "070"), evidence: .init(cardID: "sv04-070", text: "Attack: Test effect.")
    )

    private struct VerifiedCards: TechCardReading {
        func withCardText(_ candidates: [MatchupAdviceFacts.TechCandidate], format: GameFormat) async throws -> [MatchupAdviceFacts.TechCandidate] {
            candidates
        }
    }

    init() {
        viewModel = DeckStatsViewModel(adviseMatchups: AdviseMatchupsUseCase(advisor: advisor, techCards: VerifiedCards()))
    }

    @Test func adviceBelongsToTheFactsItWasAskedAbout() async {
        advisor.advice.value = ("Work on Gardevoir.", [("Iron Hands ex", "Big hits.")])
        let facts = facts(losses: 5)

        await viewModel.advise(facts)

        guard case .loaded(let advice) = viewModel.adviceState(for: facts) else {
            Issue.record("Expected advice")
            return
        }
        #expect(advice.summary == "Work on Gardevoir.")
        #expect(advice.techs.map(\.candidate) == [candidate])
        #expect(viewModel.adviceState(for: self.facts(losses: 6)) == .idle, "A new match makes it stale")
    }

    @Test func notEnoughFactsOrNoModelAsksNothing() async {
        await viewModel.advise(MatchupAdviceFacts(
            deckName: "Dragapult", archetypeName: nil, record: WinLossRecord(), hardest: [], best: nil,
            goingFirst: WinLossRecord(), goingSecond: WinLossRecord(), recent: WinLossRecord(), techCandidates: []
        ))
        advisor.availabilityBox.value = .deviceNotEligible
        await viewModel.advise(facts(losses: 5))

        #expect(advisor.adviseRequests.value.isEmpty)
    }

    @Test func historicalStatsCompareTheSelectedListAndAllVersionsUseTheCurrentList() {
        let deck = Deck(name: "Testing", format: .expanded)
        let earlier = DeckVersion(number: 1)
        earlier.cards = [DeckCard(cardID: "a", name: "Iono", count: 2, position: 0)]
        let current = DeckVersion(number: 2)
        current.cards = [DeckCard(cardID: "b", name: "Judge", count: 2, position: 0)]
        deck.versions = [current, earlier]
        let lists = ["1 Iono PAL 185\n1 Judge SVI 176\n1 Other", "1 Other", "1 Other"].map { PTCGLCodec.decode($0).list }
        func build(_ number: Int?) -> MatchupAdviceFacts {
            MatchupAdviceSections.facts(
                deck: deck, archetypeName: nil, stats: .empty, filter: DeckStatsFilter(versionNumber: number), lists: lists
            )
        }

        #expect(build(1).techCandidates.map(\.name) == ["Judge"])
        #expect(build(1).format == .expanded)
        #expect(build(2).techCandidates.map(\.name) == ["Iono"])
        #expect(build(nil).techCandidates == build(2).techCandidates)
        #expect(build(nil) != build(2), "Matching records still describe different filters")
        #expect(build(3).techCandidates.isEmpty)
    }

    @Test func noHardMatchupStillGetsASummaryWithoutTechs() async {
        let input = MatchupAdviceFacts(
            deckName: "Dragapult", archetypeName: nil, record: WinLossRecord(wins: 5), hardest: [],
            best: .init(name: "Charizard", record: WinLossRecord(wins: 5)),
            goingFirst: .init(), goingSecond: .init(), recent: .init(), techCandidates: [candidate]
        )
        await viewModel.advise(input)
        #expect(advisor.adviseRequests.value.first?.techCandidates == [])
    }

    @Test func aFailureCanBeRetried() async {
        advisor.error.value = URLError(.cancelled)
        let facts = facts(losses: 5)

        await viewModel.advise(facts)
        #expect(viewModel.adviceState(for: facts) == .failed)

        advisor.error.value = nil
        await viewModel.advise(facts)
        #expect(advisor.adviseRequests.value.count == 2)
    }

    private func facts(losses: Int) -> MatchupAdviceFacts {
        MatchupAdviceFacts(
            deckName: "Dragapult",
            archetypeName: "Dragapult",
            record: WinLossRecord(wins: 1, losses: losses),
            hardest: [MatchupAdviceFacts.Matchup(name: "Gardevoir", record: WinLossRecord(wins: 1, losses: losses))],
            best: nil,
            goingFirst: WinLossRecord(),
            goingSecond: WinLossRecord(),
            recent: WinLossRecord(),
            techCandidates: [candidate]
        )
    }
}
