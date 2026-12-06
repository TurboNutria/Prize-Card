#if os(macOS)
import SwiftUI

/// The card catalog, the image cache, then backups.
struct MacDataSettingsTab: View {
    let viewModel: SettingsViewModel

    @Environment(\.dependencies) private var dependencies

    var body: some View {
        BackupSettingsView(viewModel: BackupSettingsViewModel(dependencies: dependencies)) {
            Section {
                CatalogRefreshRow(state: viewModel.catalogState, lastUpdated: viewModel.catalogLastUpdated) {
                    viewModel.updateCatalog()
                }
                ImageCacheRow(usage: viewModel.imageUsage) {
                    Task { await viewModel.clearImages() }
                }
            } header: {
                Text(.settingsCatalogHeader)
            } footer: {
                Text(.settingsCatalogFooter)
            }
        }
        .task { await viewModel.measureImages() }
    }
}
#endif
