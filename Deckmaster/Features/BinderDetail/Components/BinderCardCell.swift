import SwiftUI

/// A card in a binder: in colour with its copies when owned, faded grey when
/// the collection no longer has it.
struct BinderCardCell: View {
    private enum Constants {
        static let namePadding: CGFloat = 8
        static let badgePadding: CGFloat = 4
        static let coverSymbol = "book.closed.fill"
    }

    let item: BinderDetailViewData.Item

    var body: some View {
        CardThumbnailView(imageBaseURL: item.imageBaseURL, quantity: item.quantity, cardName: item.name, presentation: .binder)
            .overlay(alignment: .bottom) {
                // TCGdex has no art for some cards, such as recent basic Energy.
                if item.imageBaseURL == nil {
                    Text(item.name)
                        .font(.caption.weight(.semibold))
                        .multilineTextAlignment(.center)
                        .padding(Constants.namePadding)
                }
            }
            .overlay(alignment: .bottomLeading) {
                if item.isOnCover {
                    Image(systemName: Constants.coverSymbol)
                        .font(.caption2)
                        .padding(Constants.badgePadding)
                        .background(.thinMaterial, in: .circle)
                        .padding(Constants.badgePadding)
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text(item.name))
            .accessibilityValue(accessibilityValue)
    }

    private var accessibilityValue: Text {
        item.quantity > 0 ? Text(.commonCopiesBadge(item.quantity)) : Text(.binderDetailNotOwnedAccessibilityValue)
    }
}
