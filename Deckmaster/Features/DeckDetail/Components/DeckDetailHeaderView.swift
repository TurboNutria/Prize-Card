import SwiftUI

struct DeckDetailHeaderView: View {
    private enum Constants {
        static let imageWidth: CGFloat = 180
        static let spacing: CGFloat = 8
        static let shadowOpacity = 0.25
        static let shadowRadius: CGFloat = 16
        static let shadowOffset: CGFloat = 8
    }

    let deck: Deck
    let hero: CatalogCard?
    let cardCount: Int
    let theme: CardTheme

    @ScaledMetric(relativeTo: .body) private var imageWidth = Constants.imageWidth

    var body: some View {
        VStack(spacing: Constants.spacing) {
            if let hero {
                CardImageView(imageBaseURL: hero.imageBaseURL, quality: .high, cardName: hero.name)
                    .frame(maxWidth: imageWidth)
                    .shadow(color: .black.opacity(Constants.shadowOpacity), radius: Constants.shadowRadius, y: Constants.shadowOffset)
                    .accessibilityHidden(true)
            }
            Text(deck.name)
                .font(.display(.title2))
                .multilineTextAlignment(.center)
            Text(subtitle)
                .font(.subheadline)
                .monospacedDigit()
                .foregroundStyle(theme.secondaryText)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
    }

    /// "Standard · 60 cards · v3 · Archived".
    private var subtitle: String {
        var parts = [String(localized: deck.format.title), String(localized: .deckCardCountLabel(cardCount))]
        if let version = deck.currentVersion {
            parts.append(String(localized: .deckDetailVersionLabel(version.number)))
        }
        if deck.isArchived {
            parts.append(String(localized: .deckDetailArchivedLabel))
        }
        return parts.joined(separator: TextSeparator.middleDot)
    }
}
