import SwiftUI

extension EnvironmentValues {
    /// The navigation stack's zoom state, for pages that grow out of what opened them.
    @Entry fileprivate var routeZoom: RouteZoom?
    /// The page the link around this view opens, until a view inside claims it.
    @Entry fileprivate var routeZoomTarget: Route?
}

extension View {
    /// Lets the pages of a navigation stack grow out of the link that opened
    /// them. Goes outside the stack, so the pushed pages share it.
    func routeZoomNamespace() -> some View {
        modifier(RouteZoomNamespaceModifier())
    }

    /// Marks what's inside as opening `route`. The first `routeZoomAnchor`
    /// inside becomes where the page grows from and shrinks back to.
    func routeZoomTarget(_ route: Route) -> some View {
        modifier(RouteZoomTargetModifier(route: route))
    }

    /// Where a page opened by the surrounding `routeZoomTarget` grows from.
    /// Views nested inside don't anchor it a second time.
    func routeZoomAnchor(in shape: RoundedRectangle) -> some View {
        modifier(RouteZoomAnchorModifier(shape: shape))
    }

    /// The page's side: a card grows out of the art that opened it. Opened from
    /// a row, a sidebar or a deep link, it slides in, and so does every other
    /// page: zooming into binders, sets and decks too was too much movement.
    func routeZoomDestination(_ route: Route) -> some View {
        modifier(RouteZoomDestinationModifier(route: route))
    }
}

private struct RouteZoom {
    let namespace: Namespace.ID
    let origin: RouteZoomOrigin
}

/// The anchored link tapped last. A row opening the same page doesn't set it,
/// so that page slides in rather than growing out of the middle of the screen
/// or out of another view showing the same thing.
@Observable
private final class RouteZoomOrigin {
    var route: Route?
}

private struct RouteZoomNamespaceModifier: ViewModifier {
    @Namespace private var namespace
    @State private var origin = RouteZoomOrigin()

    func body(content: Content) -> some View {
        content.environment(\.routeZoom, RouteZoom(namespace: namespace, origin: origin))
    }
}

private struct RouteZoomTargetModifier: ViewModifier {
    let route: Route

    @Environment(\.routeZoom) private var zoom

    func body(content: Content) -> some View {
        content
            .environment(\.routeZoomTarget, route)
            .simultaneousGesture(TapGesture().onEnded { zoom?.origin.route = route })
    }
}

private struct RouteZoomAnchorModifier: ViewModifier {
    let shape: RoundedRectangle

    @Environment(\.routeZoom) private var zoom
    @Environment(\.routeZoomTarget) private var route

    func body(content: Content) -> some View {
        if let zoom, let route {
            content
                .environment(\.routeZoomTarget, nil)
                .matchedTransitionSource(id: route, in: zoom.namespace) { source in
                    source.clipShape(shape)
                }
        } else {
            content
        }
    }
}

private struct RouteZoomDestinationModifier: ViewModifier {
    let route: Route

    @Environment(\.routeZoom) private var zoom
    /// Settled once the page is on screen, so it shrinks back the way it came.
    @State private var grows: Bool?

    func body(content: Content) -> some View {
        let grows = grows ?? (route.growsFromLink && zoom?.origin.route == route)
        Group {
            if let zoom, grows {
                content.zoomTransition(sourceID: route, in: zoom.namespace)
            } else {
                content
            }
        }
        .onAppear {
            self.grows = grows
            if grows { zoom?.origin.route = nil }
        }
    }
}

private extension Route {
    var growsFromLink: Bool {
        if case .card = self { true } else { false }
    }
}
