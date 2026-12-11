import SwiftUI

/// A symbol on a small tile with some volume, the way Settings marks its
/// rows. Use it as a `Label` icon in lists and the sidebar.
struct SymbolTileView: View {
    enum Constants {
        static let side: CGFloat = 28
        static let cornerRatio: CGFloat = 0.28
        static let glyphRatio: CGFloat = 0.56
        static let glyphShadowOpacity = 0.25
        static let glyphShadowRadius: CGFloat = 0.5
        static let glyphShadowY: CGFloat = 0.5
    }

    let symbol: String
    let tone: SymbolTone

    @ScaledMetric private var side: CGFloat
    @Environment(\.self) private var environment

    init(symbol: String, tone: SymbolTone, side: CGFloat = Constants.side) {
        self.symbol = symbol
        self.tone = tone
        _side = ScaledMetric(wrappedValue: side, relativeTo: .body)
    }

    var body: some View {
        DimensionalSurface(
            color: tone.color(in: environment),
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
        .frame(width: side, height: side)
        .accessibilityHidden(true)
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
