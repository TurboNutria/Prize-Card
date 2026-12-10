import SwiftUI

/// A search result in the grid: the card's art, in colour with a ×n badge
/// when owned, over its name and "DLR 116".
struct SearchCardCell: View {
    private enum Constants {
        static let spacing: CGFloat = 4
        static let textSpacing: CGFloat = 0
        static let lineLimit = 1
    }

    let card: CatalogCard
    let set: CatalogSet?
    let quantity: Int

    var body: some View {
        VStack(spacing: Constants.spacing) {
            CardThumbnailView(imageBaseURL: card.imageBaseURL, quantity: quantity, cardName: card.name)
            VStack(spacing: Constants.textSpacing) {
                Text(card.name)
                    .font(.caption)
                    .foregroundStyle(quantity > 0 ? .primary : .secondary)
                Text(verbatim: "\(set?.ptcglCode ?? set?.name ?? card.setID) \(card.localID)")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
            }
            .lineLimit(Constants.lineLimit)
        }
        .accessibilityElement(children: .combine)
        .accessibilityValue(quantity > 0 ? Text(.searchOwnedCountAccessibilityLabel(quantity)) : Text(verbatim: ""))
    }
}
