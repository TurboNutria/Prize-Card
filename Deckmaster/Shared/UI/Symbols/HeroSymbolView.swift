import SwiftUI

/// A single ink colour keeps generic states quieter than first-use illustrations.
struct HeroSymbolView: View {
    let symbol: String
    let tone: SymbolTone

    @ScaledMetric(relativeTo: .largeTitle) private var size: CGFloat = 44
    @Environment(\.self) private var environment

    var body: some View {
        Image(systemName: symbol)
            .symbolRenderingMode(.monochrome)
            .font(.system(size: size, weight: .regular))
            .foregroundStyle(tone.color(in: environment))
            .drawsOnAppear()
            .accessibilityHidden(true)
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
