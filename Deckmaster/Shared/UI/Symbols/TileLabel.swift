import SwiftUI

/// A list or sidebar row's title beside its symbol tile.
struct TileLabel: View {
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
            SymbolTileView(symbol: symbol, tone: tone)
        }
    }
}
