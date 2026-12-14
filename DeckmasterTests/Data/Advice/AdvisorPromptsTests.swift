import Foundation
import Testing
@testable import Deckmaster

struct AdvisorPromptsTests {
    @Test func theInstructionsNameTheLanguage() {
        #expect(AdvisorPrompts.instructions(language: "Spanish").contains("Write in Spanish."))
    }

    @Test func suggestionsIncludeIDsAndDistinguishUsageFromTypicalCounts() {
        let fix = DeckFix(
            line: DeckListEntry(count: 2, name: "Rare Candy", reference: nil, section: .trainer),
            cuts: [DeckFix.Cut(name: "Tech Card", count: 2)]
        )
        let staple = DeckSuggestion.staple(name: "Rare Candy", listsPlaying: 9, listCount: 10, typicalCount: 4, deckCount: 2, fix: fix)

        let prompt = AdvisorPrompts.explain([staple.fact], deckName: "Dragapult", language: "Spanish")

        #expect(prompt.contains("Deck: Dragapult."))
        #expect(prompt.contains("each explanation in Spanish"))
        #expect(prompt.contains(
            "- id: staple-rare candy | 9 of 10 recent tournament lists include Rare Candy. Typical count among those lists: 4. This deck plays 2. Fix: add 2, cutting 2 Tech Card."
        ))
    }

    @Test func copiedLabelsAreStrippedAndUnknownIDsAreRejected() {
        let facts = [SuggestionFact(id: "mulligan", text: "One"), SuggestionFact(id: "staple-rare candy", text: "Two")]
        let result = SuggestionExplanations(
            items: [
                ("staple-rare candy", "  "), ("staple-rare candy", "4 of 10 lists play 2."),
                ("id: staple-rare candy", "Second"),
                ("staple-rare candy", "Duplicate"), ("id: unknown", "Unknown"), ("mulligan", "First")
            ],
            facts: facts
        )
        #expect(result.order == ["staple-rare candy", "mulligan"])
        #expect(result.sentences == ["staple-rare candy": "Second", "mulligan": "First"])
    }

    @Test func adviceStatesTheNumbersSoTheModelDoesNotWorkThemOut() {
        let facts = MatchupAdviceFacts(
            deckName: "Dragapult",
            archetypeName: "Dragapult",
            record: WinLossRecord(wins: 7, losses: 6),
            hardest: [MatchupAdviceFacts.Matchup(name: "Gardevoir", record: WinLossRecord(wins: 1, losses: 5))],
            best: MatchupAdviceFacts.Matchup(name: "Charizard", record: WinLossRecord(wins: 6, losses: 1)),
            goingFirst: WinLossRecord(wins: 4, losses: 1),
            goingSecond: WinLossRecord(wins: 2, losses: 4),
            recent: WinLossRecord(wins: 3, losses: 2),
            techCandidates: [
                .init(name: "Iron Hands ex", listsPlaying: 4, listCount: 10,
                      reference: PrintingReference(setCode: "PAR", number: "070"), evidence: .init(cardID: "sv04-070", text: "Attack: Test effect.")),
                .init(name: "Missing text", listsPlaying: 3, listCount: 10)
            ],
            filter: DeckStatsFilter(versionNumber: 2)
        )

        let prompt = AdvisorPrompts.advise(facts, language: "Spanish")

        #expect(prompt.contains("Record: 7–6–0 over 13 matches (54% wins)."))
        #expect(prompt.contains("Hardest matchups: Gardevoir 1–5–0 (17% wins)."))
        #expect(prompt.contains("Best matchup: Charizard 6–1–0 (86% wins)."))
        #expect(prompt.contains("Going first over 5 games: 4–1–0 (80% wins). Going second over 6 games: 2–4–0 (33% wins)."))
        #expect(prompt.contains("Iron Hands ex (4 of 10 lists by name) [PAR 070]"))
        #expect(prompt.contains("Attack: Test effect."))
        #expect(prompt.contains("version 2"))
        #expect(!prompt.contains("Missing text"))
        #expect(prompt.contains("todas las preguntas en español"))
    }

    @Test func withoutCandidatesTheModelIsToldToLeaveTechsEmpty() {
        let facts = MatchupAdviceFacts(
            deckName: "Dragapult", archetypeName: nil, record: WinLossRecord(wins: 5), hardest: [], best: nil,
            goingFirst: WinLossRecord(), goingSecond: WinLossRecord(), recent: WinLossRecord(), techCandidates: []
        )
        let prompt = AdvisorPrompts.advise(facts, language: "Spanish")
        #expect(prompt.contains("There are no tech candidates: leave techs empty."))
        #expect(!prompt.contains("went first"))
    }
}
