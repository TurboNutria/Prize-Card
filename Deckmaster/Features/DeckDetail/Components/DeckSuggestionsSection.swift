import SwiftUI

/// Suggested: fixes for the deck, from our rules and from community lists of
/// its archetype. Applying one adds its copies, through the versioning policy.
struct DeckSuggestionsSection: View {
    let data: DeckSuggestionsViewData
    /// The model's order and sentences, once it has answered.
    let explanations: SuggestionExplanations?
    let titleStyle: Color
    let isApplying: Bool
    let onApply: (DeckSuggestion) -> Void

    var body: some View {
        GlassSection(title: Text(.deckSuggestionsHeader), titleStyle: titleStyle) {
            if data.suggestions.isEmpty {
                Text(.deckSuggestionsNoneLabel)
                    .foregroundStyle(.themeSecondaryText)
            }
            ForEach(explanations?.ordering(data.suggestions) ?? data.suggestions) { suggestion in
                DeckSuggestionRow(
                    suggestion: suggestion,
                    explanation: explanations?.sentence(for: suggestion),
                    isApplying: isApplying
                ) {
                    onApply(suggestion)
                }
            }
        } footer: {
            switch data.note {
            case .noArchetype?: Text(.deckSuggestionsNoArchetypeFooter)
            case .fewLists?: Text(.deckSuggestionsFewListsFooter)
            case nil: EmptyView()
            }
        }
    }
}
