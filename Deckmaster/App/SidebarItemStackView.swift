import SwiftUI

/// A tab's or a sidebar item's first page, with the pages it pushed.
struct SidebarItemStackView: View {
    let item: SidebarItem
    let navigation: NavigationModel

    var body: some View {
        NavigationStack(path: Binding { navigation.path(for: item) } set: { navigation.setPath($0, for: item) }) {
            SidebarDestinationView(item: item)
                .navigationDestination(for: Route.self) { route in
                    RouteDestinationView(route: route)
                }
        }
        .routeZoomNamespace()
        // Another item's pages are another stack.
        .id(item)
    }
}
