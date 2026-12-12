import SwiftUI

/// A card in the collection, with its copies.
struct AllCardsCardCell: View {
    private enum Constants {
        static let namePadding: CGFloat = 8
    }

    let item: AllCardsViewData.Item

    var body: some View {
        CardThumbnailView(imageBaseURL: item.imageBaseURL, quantity: item.quantity, cardName: item.name, presentation: .collection)
            .overlay(alignment: .bottom) {
                // TCGdex has no art for some cards, such as recent basic Energy.
                if item.imageBaseURL == nil {
                    Text(item.name)
                        .font(.caption.weight(.semibold))
                        .multilineTextAlignment(.center)
                        .padding(Constants.namePadding)
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text(item.name))
            .accessibilityValue(Text(.commonCopiesBadge(item.quantity)))
    }
}
