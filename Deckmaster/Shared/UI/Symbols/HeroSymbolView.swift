import SwiftUI

/// A large symbol for empty and error states: painted with its tone's lit
/// gradient, a sheen across the top, a coloured drop shadow and a soft halo
/// behind, so it reads as an object rather than a grey outline.
struct HeroSymbolView: View {
    private enum Constants {
        static let side: CGFloat = 96
        static let glyphRatio: CGFloat = 0.5
        static let haloOpacity = 0.22
        static let sheenOpacity = 0.55
        static let shadowOpacity = 0.4
        static let shadowRadius: CGFloat = 10
        static let shadowY: CGFloat = 6
    }

    let symbol: String
    let tone: SymbolTone

    @ScaledMetric(relativeTo: .largeTitle) private var side = Constants.side
    @Environment(\.self) private var environment

    var body: some View {
        let color = tone.color(in: environment)
        ZStack {
            Circle()
                .fill(RadialGradient(
                    colors: [color.opacity(Constants.haloOpacity), color.opacity(0)],
                    center: .center,
                    startRadius: 0,
                    endRadius: side / 2
                ))
            glyph
                .foregroundStyle(color.litGradient)
                .overlay {
                    glyph
                        .foregroundStyle(LinearGradient(
                            colors: [.white.opacity(Constants.sheenOpacity), .clear],
                            startPoint: .top,
                            endPoint: .center
                        ))
                        .blendMode(.plusLighter)
                }
                .shadow(color: color.opacity(Constants.shadowOpacity), radius: Constants.shadowRadius, y: Constants.shadowY)
                .drawsOnAppear()
        }
        .frame(width: side, height: side)
        .accessibilityHidden(true)
    }

    private var glyph: some View {
        Image(systemName: symbol)
            .symbolVariant(.fill)
            .symbolRenderingMode(.hierarchical)
            .imageScale(.medium)
            .font(.system(size: side * Constants.glyphRatio, weight: .medium))
    }
}

#if DEBUG
#Preview {
    HStack {
        HeroSymbolView(symbol: "rectangle.stack", tone: .decks)
        HeroSymbolView(symbol: "trophy", tone: .play)
        HeroSymbolView(symbol: "exclamationmark.triangle", tone: .warning)
    }
}
#endif
