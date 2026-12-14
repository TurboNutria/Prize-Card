/// Returns the subset of community cards whose printed text can be verified.
protocol TechCardReading {
    func withCardText(_ candidates: [MatchupAdviceFacts.TechCandidate], format: GameFormat) async throws -> [MatchupAdviceFacts.TechCandidate]
}
