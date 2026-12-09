import SwiftUI

/// The first tile on the binders shelf, which opens every card you own. It
/// matches a binder tile's size, with a tinted cover so it doesn't read as one.
struct AllCardsTileView: View {
    private enum Constants {
        static let spacing: CGFloat = 8
        static let textSpacing: CGFloat = 2
        static let symbol = "rectangle.stack.fill"
        static let coverOpacity = 0.15
    }

    let cardCount: Int
    let width: CGFloat

    var body: some View {
        VStack(alignment: .leading, spacing: Constants.spacing) {
            RoundedRectangle(cornerRadius: CardImageView.Constants.smallCornerRadius)
                .fill(.tint.opacity(Constants.coverOpacity))
                .aspectRatio(CardImageView.Constants.aspectRatio, contentMode: .fit)
                .overlay {
                    Image(systemName: Constants.symbol)
                        .font(.title)
                        .foregroundStyle(.tint)
                        .accessibilityHidden(true)
                }
            VStack(alignment: .leading, spacing: Constants.textSpacing) {
                Text(.collectionAllCardsTitle)
                    .font(.footnote.weight(.semibold))
                Text(.collectionAllCardsCountLabel(cardCount))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(width: width)
        .accessibilityElement(children: .combine)
    }
}
