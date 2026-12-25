import SwiftUI

struct FeaturedCardCell: View {
    private enum Constants {
        static let width: CGFloat = 110
        static let spacing: CGFloat = 8
        static let textSpacing: CGFloat = 2
        static let nameLineLimit = 2
        static let rarityLineLimit = 1
    }

    let card: CatalogCard

    @ScaledMetric(relativeTo: .body) private var width = Constants.width

    var body: some View {
        VStack(alignment: .leading, spacing: Constants.spacing) {
            CardImageView(imageBaseURL: card.imageBaseURL, cardName: card.name)
            VStack(alignment: .leading, spacing: Constants.textSpacing) {
                Text(card.name)
                    .font(.footnote.weight(.semibold))
                    .lineLimit(Constants.nameLineLimit)
                if let rarity = card.rarity {
                    Text(rarity)
                        .font(.caption)
                        .foregroundStyle(.themeSecondaryText)
                        .lineLimit(Constants.rarityLineLimit)
                }
            }
        }
        .frame(width: width)
        .accessibilityElement(children: .combine)
    }
}
