import Foundation
import FoundationModels

/// The on-device Apple Intelligence model. Each request gets a fresh session:
/// nothing carries over from one deck to the next.
nonisolated struct FoundationModelsAdvisor: DeckAdvising {
    private enum Constants {
        /// Explanations should read the same each time the page opens.
        static let temperature = 0.3
        static let fallbackLanguageCode = "en"
    }

    private let model: SystemLanguageModel
    /// The app's own language, which may differ from the device's.
    private let languageCode: String

    init(model: SystemLanguageModel = .default, languageCode: String? = Bundle.main.preferredLocalizations.first) {
        self.model = model
        self.languageCode = languageCode ?? Constants.fallbackLanguageCode
    }

    var availability: AdvisorAvailability {
        switch model.availability {
        case .available:
            model.supportsLocale(Locale(identifier: languageCode)) ? .available : .languageNotSupported
        case .unavailable(.deviceNotEligible):
            .deviceNotEligible
        case .unavailable(.appleIntelligenceNotEnabled):
            .appleIntelligenceOff
        case .unavailable(.modelNotReady):
            .modelNotReady
        @unknown default:
            .modelNotReady
        }
    }

    func explain(_ facts: [SuggestionFact], deckName: String) async throws -> SuggestionExplanations {
        let response = try await session().respond(
            to: AdvisorPrompts.explain(facts, deckName: deckName, language: languageName),
            generating: SuggestionExplanationsOutput.self,
            options: GenerationOptions(temperature: Constants.temperature)
        )
        return SuggestionExplanations(items: response.content.items.map { ($0.id, $0.sentence) }, facts: facts)
    }

    func advise(_ facts: MatchupAdviceFacts) async throws -> MatchupAdvice {
        let response = try await session().respond(
            to: AdvisorPrompts.advise(facts, language: languageName),
            generating: MatchupAdviceOutput.self,
            options: GenerationOptions(temperature: Constants.temperature)
        )
        return MatchupAdvice(
            summary: response.content.summary,
            techs: response.content.techs.map { ($0.name, $0.reason) },
            candidates: facts.techCandidates
        )
    }

    private func session() -> LanguageModelSession {
        LanguageModelSession(model: model, instructions: AdvisorPrompts.instructions(language: languageName))
    }

    /// "Spanish": the model follows an English name best.
    private var languageName: String {
        Locale(identifier: Constants.fallbackLanguageCode).localizedString(forLanguageCode: languageCode) ?? languageCode
    }
}
