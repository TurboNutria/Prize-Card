import Foundation
@testable import Deckmaster

/// Answers with what each test sets, and records what it was asked.
nonisolated final class FakeDeckAdvisor: DeckAdvising {
    let availabilityBox = LockedBox(AdvisorAvailability.available)
    let explanations = LockedBox(SuggestionExplanations(order: [], sentences: [:]))
    let advice = LockedBox<(summary: String, techs: [(name: String, reason: String)])>(("", []))
    let error = LockedBox<(any Error)?>(nil)
    let onExplain = LockedBox<(@Sendable (String) async -> SuggestionExplanations)?>(nil)
    let explainRequests = LockedBox<[[SuggestionFact]]>([])
    let adviseRequests = LockedBox<[MatchupAdviceFacts]>([])

    var availability: AdvisorAvailability {
        availabilityBox.value
    }

    func explain(_ facts: [SuggestionFact], deckName: String) async throws -> SuggestionExplanations {
        explainRequests.update { $0.append(facts) }
        if let error = error.value { throw error }
        if let onExplain = onExplain.value { return await onExplain(deckName) }
        return explanations.value
    }

    func advise(_ facts: MatchupAdviceFacts) async throws -> MatchupAdvice {
        adviseRequests.update { $0.append(facts) }
        if let error = error.value { throw error }
        return MatchupAdvice(summary: advice.value.summary, techs: advice.value.techs, candidates: facts.techCandidates)
    }
}
