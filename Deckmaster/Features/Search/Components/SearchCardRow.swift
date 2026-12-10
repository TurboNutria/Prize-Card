import SwiftUI

struct SearchCardRow: View {
    private enum Constants {
        static let thumbnailWidth: CGFloat = 44
        static let spacing: CGFloat = 12
        static let titleSpacing: CGFloat = 2
        static let trailingSpacing: CGFloat = 8
    }

    let card: CatalogCard
    let set: CatalogSet?
    let quantity: Int

    @ScaledMetric(relativeTo: .body) private var thumbnailWidth = Constants.thumbnailWidth

    var body: some View {
        HStack(spacing: Constants.spacing) {
            // The ×n badge sits at the end of the row, so the bare image is used here.
            CardImageView(imageBaseURL: card.imageBaseURL, cardName: card.name, showsPaperGrain: quantity <= 0)
                .saturation(quantity > 0 ? CardThumbnailView.Constants.ownedSaturation : CardThumbnailView.Constants.missingSaturation)
                .opacity(quantity > 0 ? CardThumbnailView.Constants.ownedOpacity : CardThumbnailView.Constants.missingOpacity)
                .frame(width: thumbnailWidth)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Constants.titleSpacing) {
                Text(card.name)
                Text(verbatim: "\(set?.ptcglCode ?? set?.name ?? card.setID) \(card.localID)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: Constants.trailingSpacing)
            if quantity > 0 {
                Text(.commonCopiesBadge(quantity))
                    .font(.subheadline.weight(.semibold))
                    .monospacedDigit()
                    .accessibilityLabel(.searchOwnedCountAccessibilityLabel(quantity))
            }
        }
    }
}
