import SwiftUI

/// Pushed by the deck picker. The navigation stack rebuilds it whenever the
/// sheet's toolbar changes; holding only the decks, it stays equal and the
/// queries below aren't made again, which would redraw it without end.
struct MultiDeckProxySheet: View {
    let decks: [Deck]

    var body: some View {
        MultiDeckProxyContent(decks: decks)
    }
}
