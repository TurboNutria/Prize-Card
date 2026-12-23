import SwiftUI

extension EnvironmentValues {
    /// The navigation stack's namespace, for card pages that grow out of their art.
    @Entry fileprivate var routeZoomNamespace: Namespace.ID?
    /// The page the link around this view opens, until a view inside claims it.
    @Entry fileprivate var routeZoomTarget: Route?
}

extension View {
    /// Lets the card pages of a navigation stack grow out of the card that
    /// opened them. Goes outside the stack, so the pushed pages share it.
    func routeZoomNamespace() -> some View {
        modifier(RouteZoomNamespaceModifier())
    }

    /// Marks what's inside as opening `route`. The first `routeZoomAnchor`
    /// inside becomes where the page grows from and shrinks back to.
    func routeZoomTarget(_ route: Route) -> some View {
        environment(\.routeZoomTarget, route)
    }

    /// Where a page opened by the surrounding `routeZoomTarget` grows from.
    /// Views nested inside don't anchor it a second time.
    func routeZoomAnchor(in shape: RoundedRectangle) -> some View {
        modifier(RouteZoomAnchorModifier(shape: shape))
    }

    /// The page's side: a card grows out of the art that opened it. Every
    /// other page slides in: zooming into binders, sets and decks too was too
    /// much movement. Every link to a card anchors on its art, so there's
    /// always a source to grow from. The route can change while the page is
    /// open: it shrinks back to the current one.
    func routeZoomDestination(_ route: Route) -> some View {
        modifier(RouteZoomDestinationModifier(route: route))
    }
}

private struct RouteZoomNamespaceModifier: ViewModifier {
    @Namespace private var namespace
    @State private var returnCard = ReturnCard()

    func body(content: Content) -> some View {
        content
            .environment(\.routeZoomNamespace, namespace)
            .environment(\.returnCard, returnCard)
    }
}

private struct RouteZoomAnchorModifier: ViewModifier {
    let shape: RoundedRectangle

    @Environment(\.routeZoomNamespace) private var namespace
    @Environment(\.routeZoomTarget) private var route

    func body(content: Content) -> some View {
        if let namespace, let route {
            content
                .environment(\.routeZoomTarget, nil)
                .matchedTransitionSource(id: route, in: namespace) { source in
                    source.clipShape(shape)
                }
        } else {
            content
        }
    }
}

private struct RouteZoomDestinationModifier: ViewModifier {
    let route: Route

    @Environment(\.routeZoomNamespace) private var namespace

    func body(content: Content) -> some View {
        if let namespace, case .card = route {
            content.zoomTransition(sourceID: route, in: namespace)
        } else {
            content
        }
    }
}
