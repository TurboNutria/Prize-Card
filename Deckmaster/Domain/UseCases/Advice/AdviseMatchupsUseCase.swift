/// The statistical summary can stand alone when card text isn't available.
struct AdviseMatchupsUseCase {
    let advisor: any DeckAdvising
    let techCards: any TechCardReading

    var availability: AdvisorAvailability {
        advisor.availability
    }

    func execute(_ facts: MatchupAdviceFacts) async throws -> MatchupAdvice {
        var input = facts
        input.techCandidates = []
        if !facts.hardest.isEmpty, !facts.techCandidates.isEmpty {
            do {
                input.techCandidates = try await techCards.withCardText(facts.techCandidates, format: facts.format)
            } catch is CancellationError {
                throw CancellationError()
            } catch {
                // A catalog failure should not hide matchup stats.
            }
        }
        try Task.checkCancellation()
        return try await advisor.advise(input)
    }
}
