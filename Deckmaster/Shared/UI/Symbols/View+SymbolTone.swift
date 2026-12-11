import SwiftUI

extension View {
    /// Paints an inline symbol with its tone lit from above, its secondary
    /// layers lighter, so status glyphs keep some depth at text size.
    func symbolTone(_ tone: SymbolTone) -> some View {
        modifier(SymbolToneModifier(tone: tone))
    }
}

private struct SymbolToneModifier: ViewModifier {
    let tone: SymbolTone

    @Environment(\.self) private var environment

    func body(content: Content) -> some View {
        content
            .symbolRenderingMode(.hierarchical)
            .foregroundStyle(tone.color(in: environment).litGradient)
    }
}
