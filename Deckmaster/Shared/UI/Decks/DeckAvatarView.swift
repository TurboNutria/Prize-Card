import SwiftUI

/// A deck's hero card as a circle, or a deck symbol while it has none.
struct DeckAvatarView: View {
    private enum Constants {
        static let symbol = "rectangle.stack.fill"
        static let symbolScale: CGFloat = 0.5
    }

    let cardID: String?

    @Environment(\.self) private var environment

    var body: some View {
        if let cardID {
            CardAvatarView(cardID: cardID)
        } else {
            let color = SymbolTone.decks.color(in: environment)
            DimensionalSurface(color: color, shape: Circle(), prominence: .tinted)
                .overlay {
                    GeometryReader { proxy in
                        Image(systemName: Constants.symbol)
                            .resizable()
                            .scaledToFit()
                            .symbolRenderingMode(.hierarchical)
                            .foregroundStyle(color.litGradient)
                            .frame(width: proxy.size.width * Constants.symbolScale)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }
                }
        }
    }
}
