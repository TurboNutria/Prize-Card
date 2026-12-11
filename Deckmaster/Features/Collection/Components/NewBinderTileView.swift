import SwiftUI

/// The last tile on the binders shelf: an empty cover that creates a binder.
struct NewBinderTileView: View {
    private enum Constants {
        static let spacing: CGFloat = 8
        static let symbol = "plus"
        static let dash: [CGFloat] = [6, 4]
        static let lineWidth: CGFloat = 1.5
        static let outlineOpacity = 0.45
        static let buttonSide: CGFloat = 40
    }

    let width: CGFloat

    @Environment(\.self) private var environment

    var body: some View {
        let tone = SymbolTone.collection.color(in: environment)
        VStack(alignment: .leading, spacing: Constants.spacing) {
            RoundedRectangle(cornerRadius: CardImageView.Constants.smallCornerRadius, style: .continuous)
                .strokeBorder(tone.opacity(Constants.outlineOpacity), style: StrokeStyle(lineWidth: Constants.lineWidth, dash: Constants.dash))
                .aspectRatio(CardImageView.Constants.aspectRatio, contentMode: .fit)
                .overlay {
                    SymbolTileView(symbol: Constants.symbol, tone: .collection, side: Constants.buttonSide)
                }
            Text(.sidebarNewBinderButton)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.secondary)
        }
        .frame(width: width)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(.sidebarNewBinderButton))
        .accessibilityAddTraits(.isButton)
    }
}
