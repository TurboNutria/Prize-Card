import SwiftUI

/// A first-use illustration or a simple symbol for an unavailable state.
struct EmptyStateLabel<Artwork: View>: View {
    let title: LocalizedStringResource
    let artwork: Artwork

    init(_ title: LocalizedStringResource, @ViewBuilder artwork: () -> Artwork) {
        self.title = title
        self.artwork = artwork()
    }

    init(_ title: LocalizedStringResource, symbol: String, tone: SymbolTone) where Artwork == HeroSymbolView {
        self.init(title) { HeroSymbolView(symbol: symbol, tone: tone) }
    }

    var body: some View {
        VStack(spacing: 16) {
            artwork.accessibilityHidden(true)
            Text(title)
                .font(.objectTitle)
                .multilineTextAlignment(.center)
        }
    }
}
