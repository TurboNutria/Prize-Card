import SwiftUI

/// A deck's hero card as a circle, or a deck symbol while it has none, with
/// up to two of its other Pokémon fanned out behind it like a hand.
/// The cards peek past the circle's frame without taking layout space.
struct DeckAvatarView: View {
    private enum Constants {
        static let symbol = "rectangle.stack.fill"
        static let symbolScale: CGFloat = 0.5
        static let fanCardWidth: CGFloat = 0.5
        static let fanSpread: CGFloat = 0.3
        static let fanLift: CGFloat = 0.18
        static let fanAngle: Double = 16
    }

    let cardID: String?
    var fanCardIDs: [String] = []

    @Environment(\.self) private var environment

    var body: some View {
        hero
            .background(.themeSurface, in: .circle)
            .background {
                GeometryReader { proxy in
                    let side = min(proxy.size.width, proxy.size.height)
                    ZStack {
                        ForEach(Array(fanCardIDs.enumerated()), id: \.element) { index, id in
                            let direction: CGFloat = fanCardIDs.count == 1 ? 1 : (index == 0 ? -1 : 1)
                            DeckFanCardView(cardID: id)
                                .frame(width: side * Constants.fanCardWidth)
                                .rotationEffect(.degrees(Constants.fanAngle * direction), anchor: .bottom)
                                .offset(x: side * Constants.fanSpread * direction, y: -side * Constants.fanLift)
                        }
                    }
                    .frame(width: proxy.size.width, height: proxy.size.height)
                }
            }
    }

    @ViewBuilder
    private var hero: some View {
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
