import SwiftUI

/// The Decks tab in small: a deck's cards, one short and one missing, and a
/// suggestion.
struct OnboardingDecksScene: View {
    private enum Constants {
        static let spacing: CGFloat = 12
        static let cellSpacing: CGFloat = 8
        static let bubblePadding: CGFloat = 12
        static let bubbleCornerRadius: CGFloat = 16
        static let intelligenceSymbol = "apple.intelligence"
        static let suggestionSymbol = "lightbulb"
        static let deckSize = 60
    }

    let explainsSuggestions: Bool

    var body: some View {
        OnboardingSceneCard {
            VStack(alignment: .leading, spacing: Constants.spacing) {
                HStack(alignment: .firstTextBaseline) {
                    Text(verbatim: OnboardingTourSamples.deckName)
                        .font(.objectTitle)
                    Spacer(minLength: Constants.cellSpacing)
                    Text(.onboardingDecksFormatLabel(Constants.deckSize, Constants.deckSize))
                        .font(.caption.weight(.semibold))
                        .monospacedDigit()
                        .foregroundStyle(.themeAccent)
                }
                HStack(spacing: Constants.cellSpacing) {
                    ForEach(OnboardingTourSamples.deckCells) { cell in
                        DeckCardCell(cell: cell)
                    }
                }
                Label {
                    Text(.onboardingDecksSuggestionText(OnboardingTourSamples.suggestionCut, OnboardingTourSamples.suggestionAdd))
                } icon: {
                    Image(systemName: explainsSuggestions ? Constants.intelligenceSymbol : Constants.suggestionSymbol)
                        .symbolTone(.decks)
                }
                .font(.footnote)
                .padding(Constants.bubblePadding)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(.fill.quaternary, in: .rect(cornerRadius: Constants.bubbleCornerRadius, style: .continuous))
            }
        }
    }
}
