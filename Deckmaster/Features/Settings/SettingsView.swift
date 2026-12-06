import SwiftData
import SwiftUI

struct SettingsView: View {
    private enum Constants {
        static let archetypesSymbol = "square.stack.3d.up"
        static let backupSymbol = "externaldrive"
    }

    @State private var viewModel: SettingsViewModel
    @Query(sort: \TrainerProfile.createdAt) private var profiles: [TrainerProfile]
    @Environment(\.dependencies) private var dependencies
    @Environment(\.dismiss) private var dismiss

    init(viewModel: SettingsViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        let profile = profiles.first
        NavigationStack {
            Form {
                Group {
                    Section {
                        NavigationLink {
                            ProfileView(viewModel: ProfileViewModel(
                                dependencies: dependencies,
                                name: profile?.name ?? "",
                                avatar: profile?.avatar ?? .none
                            ))
                        } label: {
                            ProfileSettingsRow(name: profile?.name ?? "", avatar: profile?.avatar ?? .none)
                        }
                    }
                    Section(.settingsAppearanceHeader) {
                        ThemeSettingsRow()
                    }
                    if viewModel.canChangeAppIcon {
                        AppIconSection(selection: viewModel.appIcon, error: viewModel.appIconError) { icon in
                            Task { await viewModel.chooseAppIcon(icon) }
                        }
                    }
                    Section(.settingsPlayHeader) {
                        NavigationLink {
                            ArchetypesSettingsView(viewModel: ArchetypesSettingsViewModel(dependencies: dependencies))
                        } label: {
                            Label(.settingsArchetypesLabel, systemImage: Constants.archetypesSymbol)
                        }
                    }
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
                    Section(.settingsDataHeader) {
                        NavigationLink {
                            BackupSettingsView(viewModel: BackupSettingsViewModel(dependencies: dependencies))
                        } label: {
                            Label(.backupTitle, systemImage: Constants.backupSymbol)
                        }
                    }
                    SettingsAboutSection()
                }
                .themedRowBackground()
            }
            .themedGroupedList()
            .navigationTitle(.settingsRootTitle)
            .inlineNavigationTitle()
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(.commonDoneButton) { dismiss() }
                }
            }
            .task { await viewModel.measureImages() }
        }
    }
}

#if DEBUG
#Preview(traits: .sampleData) {
    SettingsView(viewModel: SettingsViewModel(dependencies: .inMemory))
}
#endif
