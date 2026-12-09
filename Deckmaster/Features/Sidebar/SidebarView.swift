import SwiftData
import SwiftUI

/// The home screen: on compact width it is what the app opens on.
struct SidebarView: View {
    private enum Constants {
        static let avatarSide: CGFloat = 32
        static let settingsSymbol = "gearshape"
        #if os(macOS)
        static let minWidth: CGFloat = 240
        static let idealWidth: CGFloat = 280
        static let maxWidth: CGFloat = 360
        #endif
    }

    @Binding var selection: SidebarItem?

    @Query(sort: \TrainerProfile.createdAt) private var profiles: [TrainerProfile]
    @Environment(\.dependencies) private var dependencies
    #if os(iOS)
    @State private var isShowingSettings = false
    #endif

    var body: some View {
        List(selection: $selection) {
            Group {
                CollectionSidebarSection(viewModel: BinderActionsViewModel(dependencies: dependencies))
                    .listSectionSeparator(.visible, edges: .bottom)
                DecksSidebarSection()
                    .listSectionSeparator(.visible, edges: .bottom)
                PlaySidebarSection()
                    .listSectionSeparator(.hidden)
            }
            .listRowSeparator(.hidden)
            .listSectionSeparator(.hidden, edges: .top)
            .listRowBackground(Color.clear)
        }
        #if os(macOS)
        // The sidebar style draws the selection as a rounded capsule; plain's is a sharp bar.
        .listStyle(.sidebar)
        .navigationSplitViewColumnWidth(min: Constants.minWidth, ideal: Constants.idealWidth, max: Constants.maxWidth)
        #else
        .listStyle(.plain)
        #endif
        .scrollContentBackground(.hidden)
        .background(.themeSidebar)
        .navigationTitle(trainerName)
        #if os(iOS)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button {
                    selection = .trainer
                } label: {
                    TrainerAvatarView(avatar: profiles.first?.avatar ?? .none)
                        .frame(width: Constants.avatarSide, height: Constants.avatarSide)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Text(.sidebarTrainerButton))
            }
            // The trainer's picture is the button: glass around it would hide that it's them.
            .sharedBackgroundVisibility(.hidden)
            ToolbarItem(placement: .topBarTrailing) {
                Button(.sidebarSettingsButton, systemImage: Constants.settingsSymbol) {
                    isShowingSettings = true
                }
            }
        }
        .sheet(isPresented: $isShowingSettings) {
            SettingsView(viewModel: SettingsViewModel(dependencies: dependencies))
        }
        #else
        .safeAreaInset(edge: .bottom) {
            SidebarProfileFooter(
                name: trainerName,
                avatar: profiles.first?.avatar ?? .none,
                isSelected: selection == .trainer
            ) {
                selection = .trainer
            }
        }
        #endif
    }

    private var trainerName: String {
        let name = profiles.first?.name ?? ""
        return name.isEmpty ? String(localized: .commonDefaultTrainerNameLabel) : name
    }
}
