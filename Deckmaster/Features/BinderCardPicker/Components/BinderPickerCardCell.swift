import SwiftUI

/// A card to choose: a check when chosen, faded when it's already in the
/// binder, grey when the collection doesn't have it.
struct BinderPickerCardCell: View {
    private enum Constants {
        static let namePadding: CGFloat = 8
        static let checkPadding: CGFloat = 4
        static let alreadyInOpacity = 0.4
        static let checkSymbol = "checkmark.circle.fill"
        /// A chosen card sits a little deeper, as if pressed into the page.
        static let selectedScale: CGFloat = 0.94
    }

    let item: BinderCardPickerViewData.Item
    let isSelected: Bool
    let isInBinder: Bool

    var body: some View {
        CardImageView(imageBaseURL: item.imageBaseURL, cardName: item.name, showsPaperGrain: !item.isOwned)
            .overlay(alignment: .bottom) {
                if item.imageBaseURL == nil {
                    Text(item.name)
                        .font(.caption.weight(.semibold))
                        .multilineTextAlignment(.center)
                        .padding(Constants.namePadding)
                }
            }
            .saturation(item.isOwned ? CardThumbnailView.Constants.ownedSaturation : CardThumbnailView.Constants.missingSaturation)
            .opacity(opacity)
            .overlay(alignment: .topTrailing) {
                if isSelected || isInBinder {
                    Image(systemName: Constants.checkSymbol)
                        .font(.title3)
                        .symbolRenderingMode(.palette)
                        .foregroundStyle(.white, isInBinder ? AnyShapeStyle(Color.secondary) : AnyShapeStyle(.themeHighlight))
                        .padding(Constants.checkPadding)
                        .transition(.scale.combined(with: .opacity))
                }
            }
            .scaleEffect(isSelected ? Constants.selectedScale : 1)
            .animation(Motion.pop, value: isSelected)
            .sensoryFeedback(.selection, trigger: isSelected)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text(item.name))
            .accessibilityValue(accessibilityValue)
            .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    /// Missing or already in: whichever fades it more, so both don't compound.
    private var opacity: Double {
        min(
            item.isOwned ? CardThumbnailView.Constants.ownedOpacity : CardThumbnailView.Constants.missingOpacity,
            isInBinder ? Constants.alreadyInOpacity : 1
        )
    }

    private var accessibilityValue: Text {
        if isInBinder {
            Text(.binderPickerInBinderAccessibilityValue)
        } else if !item.isOwned {
            Text(.binderDetailNotOwnedAccessibilityValue)
        } else {
            Text(verbatim: "")
        }
    }
}
