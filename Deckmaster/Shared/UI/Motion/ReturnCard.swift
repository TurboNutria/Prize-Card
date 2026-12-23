import Observation
import SwiftUI

/// The card a pager was swiped to. The list underneath scrolls to it, so going
/// back shrinks the page into that card and not into the middle of the screen.
@Observable
final class ReturnCard {
    var cardID: String?
}

extension EnvironmentValues {
    /// One per navigation stack, set by `routeZoomNamespace()`.
    @Entry var returnCard: ReturnCard?
}
