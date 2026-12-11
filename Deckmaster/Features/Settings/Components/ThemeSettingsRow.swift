import SwiftUI

struct ThemeSettingsRow: View {
    private enum Constants {
        static let symbol = "paintpalette"
    }

    @AppStorage(AppTheme.storageKey) private var theme: AppTheme = .classic

    var body: some View {
        NavigationLink {
            ThemeSettingsView()
        } label: {
            LabeledContent {
                Text(theme.name)
            } label: {
                TileLabel(.settingsThemeLabel, symbol: Constants.symbol, tone: .appearance)
            }
        }
    }
}
