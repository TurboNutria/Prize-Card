import SwiftUI

/// The single-column page's header: the art over the card's name.
struct CardDetailHeaderView: View {
    private enum Constants {
        static let imageWidth: CGFloat = 260
        static let spacing: CGFloat = 10
    }

    let card: CatalogCard
    let set: CatalogSet?
    let theme: CardTheme
    let variants: [CardVariant]
    @Binding var selectedVariant: CardVariant?

    @ScaledMetric(relativeTo: .body) private var imageWidth = Constants.imageWidth

    var body: some View {
        VStack(spacing: Constants.spacing) {
            CardDetailArtView(card: card, variants: variants, selectedVariant: $selectedVariant)
                .frame(maxWidth: imageWidth)
            CardDetailTitleView(card: card, set: set, theme: theme)
        }
        .frame(maxWidth: .infinity)
    }
}
