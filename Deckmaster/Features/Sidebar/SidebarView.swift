import SwiftData
import SwiftUI

/// The sidebar on regular width: the sections, then the binders, the favorite
/// decks and the recent events, each group titled by what it lists.
struct SidebarView: View {
    #if os(macOS)
    private enum Constants {
        static let minWidth: CGFloat = 240
        static let idealWidth: CGFloat = 280
        static let maxWidth: CGFloat = 360
    }
    #endif

    @Binding var selection: SidebarItem?

    @Query(sort: \TrainerProfile.createdAt) private var profiles: [TrainerProfile]
    @Environment(\.dependencies) private var dependencies

    var body: some View {
        List(selection: $selection) {
            Group {
                Section {
                    ForEach(AppSection.allCases) { section in
                        SidebarSectionRow(section: section, avatar: profiles.first?.avatar ?? .none)
                            .sidebarRow(.section(section))
                    }
                }
                BindersSidebarSection(viewModel: BinderActionsViewModel(dependencies: dependencies))
                FavoriteDecksSidebarSection()
                RecentEventsSidebarSection()
            }
            .listRowSeparator(.hidden)
            .listSectionSeparator(.hidden)
            .listRowBackground(Color.clear)
        }
        #if os(macOS)
        // The sidebar style draws the selection as a rounded capsule; plain's is a sharp bar.
        .listStyle(.sidebar)
        .navigationSplitViewColumnWidth(min: Constants.minWidth, ideal: Constants.idealWidth, max: Constants.maxWidth)
        #else
        .listStyle(.plain)
        .navigationTitle(trainerName)
        // The page's backdrop runs under the sidebar, which the system frosts
        // as one sheet of glass. The Duo's would be an opaque column otherwise.
        .navigationBackground(.clear)
        #endif
        .environment(\.sidebarSelection, selection)
        .scrollContentBackground(.hidden)
    }

    private var trainerName: String {
        let name = profiles.first?.name ?? ""
        return name.isEmpty ? String(localized: .commonDefaultTrainerNameLabel) : name
    }
}
