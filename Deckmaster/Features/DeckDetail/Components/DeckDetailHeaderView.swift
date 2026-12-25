import SwiftUI

/// The deck's hero card, name and format on a plate of glass. With room, the
/// card is larger and stands proud of the plate.
struct DeckDetailHeaderView: View {
    private enum Constants {
        static let imageWidth: CGFloat = 180
        static let thumbnailWidth: CGFloat = 48
        static let spacing: CGFloat = 8
        static let shadowOpacity = 0.25
        static let shadowRadius: CGFloat = 16
        static let shadowOffset: CGFloat = 8
        /// How much of the large card's height rises above the plate.
        static let overhangShare: CGFloat = 0.55
    }

    let deck: Deck
    let hero: CatalogCard?
    let cardCount: Int
    let theme: CardTheme
    let isCompact: Bool

    @ScaledMetric(relativeTo: .body) private var thumbnailWidth = Constants.thumbnailWidth
    @ScaledMetric(relativeTo: .body) private var imageWidth = Constants.imageWidth

    var body: some View {
        let layout = isCompact
            ? AnyLayout(HStackLayout(spacing: Constants.spacing * 2))
            : AnyLayout(VStackLayout(spacing: Constants.spacing))
        layout {
            if let hero {
                CardImageView(imageBaseURL: hero.imageBaseURL, quality: isCompact ? .low : .high, cardName: hero.name)
                    .frame(maxWidth: isCompact ? thumbnailWidth : imageWidth)
                    .shadow(color: .black.opacity(Constants.shadowOpacity), radius: Constants.shadowRadius, y: Constants.shadowOffset)
                    .accessibilityHidden(true)
            }
            VStack(alignment: isCompact ? .leading : .center, spacing: Constants.spacing) {
                Text(deck.name)
                    .font(.display(.title2))
                    .accessibilityAddTraits(.isHeader)
                Text(subtitle)
                    .font(.subheadline)
                    .monospacedDigit()
                    .foregroundStyle(theme.secondaryText)
            }
            .multilineTextAlignment(isCompact ? .leading : .center)
        }
        .frame(maxWidth: .infinity, alignment: isCompact ? .leading : .center)
        .glassPlate(overhang: overhang)
    }

    private var overhang: CGFloat {
        isCompact || hero == nil ? .zero : imageWidth / CardImageView.Constants.aspectRatio * Constants.overhangShare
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
