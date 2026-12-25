import SwiftUI

/// A tab's or a sidebar item's first page, with the pages it pushed.
struct SidebarItemStackView: View {
    let item: SidebarItem
    let navigation: NavigationModel

    @State private var returnCard = ReturnCard()

    var body: some View {
        NavigationStack(path: Binding { navigation.path(for: item) } set: { navigation.setPath($0, for: item) }) {
            // Set on each page: inside a split view, pushed pages don't get
            // what's set outside the stack.
            SidebarDestinationView(item: item)
                .environment(\.returnCard, returnCard)
                .navigationDestination(for: Route.self) { route in
                    RouteDestinationView(route: route)
                        .environment(\.returnCard, returnCard)
                }
        }
        .routeZoomNamespace()
        // Another item's pages are another stack.
        .id(item)
    }
}
