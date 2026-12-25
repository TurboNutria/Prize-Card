import Observation
import SwiftUI

/// The card a pager was swiped to. The list underneath scrolls to it, so going
/// back shrinks the page into that card and not into the middle of the screen.
@Observable
final class ReturnCard {
    var cardID: String?
}

extension EnvironmentValues {
    /// One per navigation stack.
    @Entry var returnCard: ReturnCard?
}

extension View {
    /// Scrolls what's inside to the card a pager was swiped to. The cards
    /// must be identified by their card id.
    func scrollsToReturnCard() -> some View {
        modifier(ReturnCardScrollModifier())
    }
}

private struct ReturnCardScrollModifier: ViewModifier {
    @Environment(\.returnCard) private var returnCard

    func body(content: Content) -> some View {
        ScrollViewReader { proxy in
            content
                .onChange(of: returnCard?.cardID) { _, cardID in
                    // Only as far as needed: a card already in view stays put.
                    if let cardID { proxy.scrollTo(cardID) }
                }
        }
    }
}
