import SwiftUI

/// A card in the deck: in colour with "×4" when the collection covers every
/// copy, faded grey with "2/4" when it doesn't.
struct DeckCardCell: View {
    private enum Constants {
        static let badgePadding: CGFloat = 4
        static let badgeHorizontalPadding: CGFloat = 5
        static let badgeVerticalPadding: CGFloat = 2
        static let namePadding: CGFloat = 8
        static let notLegalSymbol = "exclamationmark.triangle.fill"
    }

    let cell: DeckDetailViewData.Cell

    var body: some View {
        CardImageView(imageBaseURL: cell.imageBaseURL, cardName: cell.name, showsPaperGrain: !cell.isComplete)
            .overlay(alignment: .bottom) {
                // TCGdex has no art for some cards, such as recent basic Energy.
                if cell.imageBaseURL == nil {
                    Text(cell.name)
                        .font(.caption.weight(.semibold))
                        .multilineTextAlignment(.center)
                        .padding(Constants.namePadding)
                }
            }
            // Faded as one picture, so the placeholder doesn't show through a token.
            .compositingGroup()
            .saturation(cell.isComplete ? CardThumbnailView.Constants.ownedSaturation : CardThumbnailView.Constants.missingSaturation)
            .opacity(cell.isComplete ? CardThumbnailView.Constants.ownedOpacity : CardThumbnailView.Constants.missingOpacity)
            .overlay(alignment: .topTrailing) {
                Text(badge)
                    .font(.caption2.bold())
                    .monospacedDigit()
                    .padding(.horizontal, Constants.badgeHorizontalPadding)
                    .padding(.vertical, Constants.badgeVerticalPadding)
                    .background(.thinMaterial, in: .capsule)
                    .padding(Constants.badgePadding)
            }
            .overlay(alignment: .bottomLeading) {
                // Outside the grey, so it stays visible on missing cards.
                if cell.isNotLegal {
                    Label(.deckDetailNotLegalBadge, systemImage: Constants.notLegalSymbol)
                        .labelStyle(.iconOnly)
                        .font(.title3)
                        .symbolRenderingMode(.multicolor)
                        .padding(Constants.badgePadding)
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text(cell.name))
            .accessibilityValue(Text(.deckDetailCardAccessibilityValue(cell.count, cell.owned)))
            .accessibilityHint(cell.isNotLegal ? Text(.deckDetailNotLegalBadge) : Text(verbatim: ""))
    }

    private var badge: LocalizedStringResource {
        cell.isComplete ? .commonCopiesBadge(cell.count) : .deckDetailOwnedOfNeededBadge(cell.owned, cell.count)
    }
}
