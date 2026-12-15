import SwiftData
import SwiftUI

struct SettingsView: View {
    private enum Constants {
        static let archetypesSymbol = "square.stack.3d.up"
        static let backupSymbol = "externaldrive"
    }

    @AppStorage(SoundEffects.enabledKey) private var soundEffects = true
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
                            ProfileView(viewModel: ProfileViewModel(dependencies: dependencies, profile: profile))
                        } label: {
                            ProfileSettingsRow(name: profile?.name ?? "", avatar: profile?.avatar ?? .none)
                        }
                    }
                    Section(.settingsAppearanceHeader) {
                        AppearanceSettingsPicker()
                        ThemeSettingsRow()
                    }
                    if viewModel.canChangeAppIcon {
                        AppIconSection(selection: viewModel.appIcon, error: viewModel.appIconError) { icon in
                            Task { await viewModel.chooseAppIcon(icon) }
                        }
                    }
                    Section {
                        Toggle(isOn: $soundEffects) {
                            Label(.settingsSoundEffects, systemImage: "speaker.wave.2")
                        }
                    }
                    Section(.settingsPlayHeader) {
                        NavigationLink {
                            ArchetypesSettingsView(viewModel: ArchetypesSettingsViewModel(dependencies: dependencies))
                        } label: {
                            TileLabel(.settingsArchetypesLabel, symbol: Constants.archetypesSymbol, tone: .archetypes)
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
                            TileLabel(.backupTitle, symbol: Constants.backupSymbol, tone: .data)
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
