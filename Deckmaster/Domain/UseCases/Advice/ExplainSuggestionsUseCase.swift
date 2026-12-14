import OSLog

/// Shared by deck pages for the life of this advisor and its app language.
/// Keep successful responses in memory only. Multiple windows can await
/// the same generation even if the first page closes.
final class ExplainSuggestionsUseCase {
    struct Request: Hashable {
        let deckName: String
        let facts: [SuggestionFact]

        init(_ suggestions: [DeckSuggestion], deckName: String) {
            self.deckName = deckName
            self.facts = suggestions.map(\.fact)
        }
    }

    private static let capacity = 12
    private let advisor: any DeckAdvising
    private var cache: [(request: Request, result: SuggestionExplanations)] = []
    private var pending: [Request: Task<SuggestionExplanations?, Never>] = [:]

    init(advisor: any DeckAdvising) {
        self.advisor = advisor
    }

    func execute(_ request: Request) async -> SuggestionExplanations? {
        guard !Task.isCancelled, !request.facts.isEmpty, advisor.availability.isAvailable else { return nil }
        if let hit = cache.first(where: { $0.request == request }) { return hit.result }
        if let task = pending[request] { return await task.value }

        let task = Task<SuggestionExplanations?, Never> { [advisor] in
            do {
                return try await advisor.explain(request.facts, deckName: request.deckName)
            } catch is CancellationError {
                return nil
            } catch {
                Logger.advice.error("Explaining suggestions failed: \(error)")
                return nil
            }
        }
        pending[request] = task
        let result = await task.value
        pending[request] = nil
        if let result, !result.sentences.isEmpty {
            if cache.count >= Self.capacity { cache.removeFirst() }
            cache.append((request, result))
        }
        return result
    }
}
