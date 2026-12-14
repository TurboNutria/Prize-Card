import Foundation

extension DeckSuggestion {
    /// The card it's about, or what it's about.
    var title: String {
        switch self {
        case .missingPreEvolution(let card, _, _): card
        case .mulliganRisk: String(localized: .deckSuggestionsMulliganTitle)
        case .staple(let name, _, _, _, _, _): name
        }
    }

    /// These facts stay visible alongside any generated explanation.
    var detail: String {
        switch self {
        case .missingPreEvolution(_, let evolvesFrom, _):
            String(localized: .deckSuggestionsMissingPreEvolutionDetail(evolvesFrom))
        case .mulliganRisk(let basicCount, let chance):
            String(localized: .deckSuggestionsMulliganDetail(basicCount, chance.formatted(.wholePercent)))
        case .staple(_, let listsPlaying, let listCount, let typicalCount, let deckCount, let fix):
            [String(localized: .deckSuggestionsStapleDetail(listsPlaying, listCount, typicalCount, deckCount)), fix.cutsText]
                .compactMap(\.self)
                .joined(separator: " ")
        }
    }

    /// "Add 2", or "Swap" when the fix also cuts cards.
    var applyTitle: LocalizedStringResource? {
        guard let fix else { return nil }
        return fix.cuts.isEmpty ? .deckSuggestionsAddButton(fix.copies) : .deckSuggestionsSwapButton
    }
}

extension DeckFix {
    /// "Cuts 1 Crushing Hammer and 1 Judge.", or nil without cuts.
    var cutsText: String? {
        guard !cuts.isEmpty else { return nil }
        let cards = cuts.map { String(localized: .deckSuggestionsCutItem($0.count, $0.name)) }
        return String(localized: .deckSuggestionsCutsDetail(cards.formatted(.list(type: .and))))
    }
}
