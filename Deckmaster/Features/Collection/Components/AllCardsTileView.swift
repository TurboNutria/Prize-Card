import SwiftUI

/// The first tile on the binders shelf, which opens every card you own. It
/// matches a binder tile's size, with a tinted cover so it doesn't read as one.
struct AllCardsTileView: View {
    private enum Constants {
        static let spacing: CGFloat = 8
        static let textSpacing: CGFloat = 2
        static let symbol = "rectangle.portrait.on.rectangle.portrait"
        static let spineWidth: CGFloat = 9
    }

    let cardCount: Int
    let width: CGFloat

    @Environment(\.self) private var environment

    var body: some View {
        let tone = SymbolTone.collection.color(in: environment)
        let shape = RoundedRectangle(cornerRadius: CardImageView.Constants.smallCornerRadius, style: .continuous)
        VStack(alignment: .leading, spacing: Constants.spacing) {
            shape
                .fill(.themeSurface)
                .aspectRatio(CardImageView.Constants.aspectRatio, contentMode: .fit)
                .overlay {
                    tone.opacity(0.18)
                    SecurityPrintView()
                    Image(systemName: Constants.symbol)
                        .font(.largeTitle.weight(.medium))
                        .foregroundStyle(tone)
                        .shadow(color: .white.opacity(0.25), radius: 0, y: 1)
                        .padding(.leading, Constants.spineWidth)
                }
                .overlay(alignment: .leading) {
                    Rectangle()
                        .fill(tone.opacity(0.22))
                        .frame(width: Constants.spineWidth)
                        .overlay(alignment: .trailing) { Divider() }
                }
                .clipShape(shape)
                .overlay(shape.strokeBorder(tone.opacity(0.3)))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Constants.textSpacing) {
                Text(.collectionAllCardsTitle)
                    .font(.footnote.weight(.semibold))
                Text(.collectionAllCardsCountLabel(cardCount))
                    .rollingNumber(cardCount)
                    .font(.caption)
                    .foregroundStyle(.themeSecondaryText)
            }
        }
        .frame(width: width)
        .accessibilityElement(children: .combine)
    }
}
