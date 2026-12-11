import SwiftUI

/// The first tile on the binders shelf, which opens every card you own. It
/// matches a binder tile's size, with a tinted cover so it doesn't read as one.
struct AllCardsTileView: View {
    private enum Constants {
        static let spacing: CGFloat = 8
        static let textSpacing: CGFloat = 2
        static let symbol = "rectangle.stack.fill"
        static let glyphShadowOpacity = 0.35
        static let glyphShadowRadius: CGFloat = 6
        static let glyphShadowY: CGFloat = 3
    }

    let cardCount: Int
    let width: CGFloat

    @Environment(\.self) private var environment

    var body: some View {
        let tone = SymbolTone.collection.color(in: environment)
        let shape = RoundedRectangle(cornerRadius: CardImageView.Constants.smallCornerRadius, style: .continuous)
        VStack(alignment: .leading, spacing: Constants.spacing) {
            DimensionalSurface(color: tone, shape: shape, prominence: .tinted)
                .aspectRatio(CardImageView.Constants.aspectRatio, contentMode: .fit)
                .routeZoomAnchor(in: shape)
                .overlay {
                    Image(systemName: Constants.symbol)
                        .font(.largeTitle)
                        .symbolRenderingMode(.hierarchical)
                        .foregroundStyle(tone.litGradient)
                        .shadow(color: tone.opacity(Constants.glyphShadowOpacity), radius: Constants.glyphShadowRadius, y: Constants.glyphShadowY)
                        .accessibilityHidden(true)
                }
            VStack(alignment: .leading, spacing: Constants.textSpacing) {
                Text(.collectionAllCardsTitle)
                    .font(.footnote.weight(.semibold))
                Text(.collectionAllCardsCountLabel(cardCount))
                    .rollingNumber(cardCount)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(width: width)
        .accessibilityElement(children: .combine)
    }
}
