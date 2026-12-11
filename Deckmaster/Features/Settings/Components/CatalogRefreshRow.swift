import SwiftUI

struct CatalogRefreshRow: View {
    private enum Constants {
        static let spacing: CGFloat = 4
        static let symbol = "arrow.clockwise"
    }

    let state: CatalogRefreshState
    let lastUpdated: Date?
    let onUpdate: () -> Void

    var body: some View {
        Button(action: onUpdate) {
            Label {
                VStack(alignment: .leading, spacing: Constants.spacing) {
                    Text(.settingsUpdateCatalogButton)
                    CatalogRefreshStatusView(state: state, lastUpdated: lastUpdated)
                        .font(.footnote)
                }
            } icon: {
                SymbolTileView(symbol: Constants.symbol, tone: .catalog)
            }
        }
        .disabled(isUpdating)
    }

    private var isUpdating: Bool {
        if case .updating = state { true } else { false }
    }
}
