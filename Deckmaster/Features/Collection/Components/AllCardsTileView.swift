import SwiftUI

/// The tile between the binders and the sets that opens every card you own.
struct AllCardsTileView: View {
    private enum Constants {
        static let spacing: CGFloat = 12
        static let textSpacing: CGFloat = 2
        static let padding: CGFloat = 16
        static let symbol = "rectangle.stack.fill"
        static let chevronSymbol = "chevron.right"
    }

    let cardCount: Int

    var body: some View {
        HStack(spacing: Constants.spacing) {
            Image(systemName: Constants.symbol)
                .font(.title2)
                .foregroundStyle(.tint)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Constants.textSpacing) {
                Text(.collectionAllCardsTitle)
                    .font(.headline)
                Text(.collectionAllCardsCountLabel(cardCount))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: Constants.spacing)
            Image(systemName: Constants.chevronSymbol)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.tertiary)
                .accessibilityHidden(true)
        }
        .padding(Constants.padding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassEffect(.regular.interactive(), in: .tileRect)
        .tintedBorder(.tileRect)
        .contentShape(.tileRect)
        .accessibilityElement(children: .combine)
    }
}
