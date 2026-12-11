import SwiftUI

/// The title and hero symbol of a `ContentUnavailableView`.
struct EmptyStateLabel: View {
    let title: LocalizedStringResource
    let symbol: String
    let tone: SymbolTone

    init(_ title: LocalizedStringResource, symbol: String, tone: SymbolTone) {
        self.title = title
        self.symbol = symbol
        self.tone = tone
    }

    var body: some View {
        Label {
            Text(title)
        } icon: {
            HeroSymbolView(symbol: symbol, tone: tone)
        }
    }
}
