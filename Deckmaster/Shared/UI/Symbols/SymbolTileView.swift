import SwiftUI

/// Settings uses a dimensional tile. Navigation uses the same symbol
/// without a background, preserving the label alignment.
struct SymbolTileView: View {
    enum Constants {
        static let side: CGFloat = 28
        static let cornerRatio: CGFloat = 0.28
        static let glyphRatio: CGFloat = 0.56
        static let glyphShadowOpacity = 0.25
        static let glyphShadowRadius: CGFloat = 0.5
        static let glyphShadowY: CGFloat = 0.5
    }

    enum Appearance {
        case tile
        case navigation
    }

    let appearance: Appearance
    let symbol: String
    let tone: SymbolTone

    @ScaledMetric private var side: CGFloat
    @Environment(\.self) private var environment

    init(symbol: String, tone: SymbolTone, side: CGFloat = Constants.side, appearance: Appearance = .tile) {
        self.appearance = appearance
        self.symbol = symbol
        self.tone = tone
        _side = ScaledMetric(wrappedValue: side, relativeTo: .body)
    }

    var body: some View {
        Group {
            switch appearance {
            case .navigation:
                Image(systemName: symbol)
                    .symbolRenderingMode(.monochrome)
                    .font(.system(size: side * 0.72, weight: .medium))
                    .foregroundStyle(tone.color(in: environment))
            case .tile:
                tile
            }
        }
        .frame(width: side, height: side)
        .accessibilityHidden(true)
    }

    private var tile: some View {
        DimensionalSurface(
            color: tone.fillColor(in: environment),
            shape: RoundedRectangle(cornerRadius: side * Constants.cornerRatio, style: .continuous)
        )
        .overlay {
            Image(systemName: symbol)
                .symbolVariant(.fill)
                .symbolRenderingMode(.hierarchical)
                .imageScale(.medium)
                .font(.system(size: side * Constants.glyphRatio, weight: .semibold))
                .foregroundStyle(tone.glyphColor(in: environment))
                .shadow(color: .black.opacity(Constants.glyphShadowOpacity), radius: Constants.glyphShadowRadius, y: Constants.glyphShadowY)
        }
    }
}

#if DEBUG
#Preview {
    List {
        Label { Text(verbatim: "Collection") } icon: { SymbolTileView(symbol: "square.grid.2x2", tone: .collection) }
        Label { Text(verbatim: "Decks") } icon: { SymbolTileView(symbol: "rectangle.stack", tone: .decks) }
        Label { Text(verbatim: "Play") } icon: { SymbolTileView(symbol: "trophy", tone: .play) }
    }
    .appTheme(.green)
}
#endif
