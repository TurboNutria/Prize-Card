import Testing
@testable import Deckmaster

struct MatchupAdviceTests {
    private let candidates = [
        MatchupAdviceFacts.TechCandidate(
            name: "Iron Hands ex", listsPlaying: 4, listCount: 10,
            reference: PrintingReference(setCode: "PAR", number: "070"), evidence: .init(cardID: "sv04-070", text: "Attack: Test effect.")
        ),
        MatchupAdviceFacts.TechCandidate(name: "Spikemuth Gym", listsPlaying: 3, listCount: 10),
    ]

    @Test func keepsOnlyCandidatesOnceWithAReason() {
        let advice = MatchupAdvice(
            summary: "  Work on Gardevoir.  ",
            techs: [
                ("IRON HANDS ex", "Takes extra prizes against Gardevoir."),
                ("Made Up Card", "Sounds great."),
                ("Iron Hands ex", "Again."),
                ("Spikemuth Gym", "Unsupported without card text."),
                ("Iron Hands ex", "   "),
            ],
            candidates: candidates
        )

        #expect(advice.summary == "Work on Gardevoir.")
        #expect(advice.techs.map(\.candidate.name) == ["Iron Hands ex"])
        #expect(advice.techs.first?.reason == "Takes extra prizes against Gardevoir.")
    }
}
