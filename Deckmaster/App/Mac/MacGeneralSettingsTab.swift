#if os(macOS)
import SwiftData
import SwiftUI

/// The trainer's profile and the app's colours, edited in place.
struct MacGeneralSettingsTab: View {
    @Query(sort: \TrainerProfile.createdAt) private var profiles: [TrainerProfile]
    @Environment(\.dependencies) private var dependencies

    var body: some View {
        let profile = profiles.first
        Form {
            Group {
                ProfileSections(viewModel: ProfileViewModel(dependencies: dependencies, profile: profile))
                Section(.settingsAppearanceHeader) {
                    AppearanceSettingsPicker()
                }
                ThemeSettingsSection(header: .settingsThemeLabel)
            }
            .themedRowBackground()
        }
        .themedGroupedList()
    }
}
#endif
