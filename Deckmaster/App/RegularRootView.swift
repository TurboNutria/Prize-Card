import SwiftUI

/// Regular width: the sidebar, and the selected item's pages beside it.
struct RegularRootView: View {
    private enum Constants {
        /// Room for the sidebar and a two-column detail page.
        static let minWindowSize = CGSize(width: 900, height: 600)
    }

    let navigation: NavigationModel

    @Environment(\.scenePhase) private var scenePhase
    @State private var columnVisibility = NavigationSplitViewVisibility.automatic
    @State private var isLandscape = false

    var body: some View {
        NavigationSplitView(columnVisibility: $columnVisibility) {
            SidebarView(selection: Binding { navigation.selection } set: { item in
                if let item { navigation.select(item) }
            })
        } detail: {
            SidebarItemStackView(item: navigation.selection, navigation: navigation)
        }
        #if os(iOS)
        // The split view writes back what it shows, so the binding keeps the
        // portrait "hidden" through a turn to landscape. A turn hands the
        // choice back to the system, as UIKit's split view does. Snapshot
        // layouts in the background don't count.
        .onGeometryChange(for: Bool.self) { $0.size.width > $0.size.height } action: { isLandscape in
            self.isLandscape = isLandscape
            if scenePhase == .active { columnVisibility = .automatic }
        }
        #endif
        #if os(macOS)
        .frame(minWidth: Constants.minWindowSize.width, minHeight: Constants.minWindowSize.height)
        #endif
        .onChange(of: columnVisibility) { _, visibility in
            // In portrait the sidebar slides over the page, under a search
            // keyboard. A turn's reset and the split view's answer to it leave
            // the keyboard alone.
            guard !isLandscape, visibility != .detailOnly, visibility != .automatic else { return }
            Keyboard.dismiss()
        }
    }
}
