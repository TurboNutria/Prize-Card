import SwiftUI

struct AppearanceSettingsPicker: View {
    @AppStorage(AppAppearance.storageKey) private var selection: AppAppearance = .system

    var body: some View {
        Picker(selection: $selection) {
            ForEach(AppAppearance.allCases, id: \.self) { appearance in
                Text(appearance.name)
                    .tag(appearance)
            }
        } label: {
            TileLabel(.settingsAppearanceModeLabel, symbol: "circle.lefthalf.filled", tone: .appearance)
        }
        .pickerStyle(.menu)
    }
}
