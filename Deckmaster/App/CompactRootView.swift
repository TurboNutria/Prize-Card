import SwiftUI

/// Compact width: a tab per section, each keeping its own pages.
struct CompactRootView: View {
    let navigation: NavigationModel

    var body: some View {
        TabView(selection: Binding { navigation.selection.section } set: { navigation.select(.section($0)) }) {
            ForEach([AppSection.collection, .decks, .play, .trainer]) { section in
                Tab(section.title, systemImage: section.symbol, value: section) {
                    SidebarItemStackView(item: .section(section), navigation: navigation)
                }
            }
            Tab(value: AppSection.search, role: .search) {
                SidebarItemStackView(item: .section(.search), navigation: navigation)
            }
        }
    }
}
