import Foundation

/// How the model reads a suggestion: in English, whatever the app's language,
/// since it's a prompt and never shown.
nonisolated extension DeckSuggestion {
    var fact: SuggestionFact {
        let text = switch self {
        case .missingPreEvolution(let card, let evolvesFrom, let fix):
            "\(card) evolves from \(evolvesFrom), which the deck doesn't play. Fix: add \(fix.copies) \(evolvesFrom)."
        case .mulliganRisk(let basicCount, let chance):
            "The deck has \(basicCount) Basic Pokémon, so \(Int((chance * 100).rounded()))% of opening hands have none."
        case .staple(let name, let listsPlaying, let listCount, let typicalCount, let deckCount, let fix):
            "\(listsPlaying) of \(listCount) recent tournament lists include \(name). "
                + "Typical count among those lists: \(typicalCount). This deck plays \(deckCount). "
                + "Fix: add \(fix.copies)" + (fix.cuts.isEmpty ? "." : ", cutting " + fix.cuts.map { "\($0.count) \($0.name)" }.joined(separator: " and ") + ".")
        }
        return SuggestionFact(id: id, text: text)
    }
}
