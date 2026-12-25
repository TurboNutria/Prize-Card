import SwiftUI

struct SetCardCell: View {
    private enum Constants {
        static let spacing: CGFloat = 4
    }

    let item: SetDetailViewData.Item

    var body: some View {
        VStack(spacing: Constants.spacing) {
            CardThumbnailView(imageBaseURL: item.imageBaseURL, quantity: item.quantity, cardName: item.name, presentation: .set)
            Text(item.printedNumber)
                .font(.caption2)
                .foregroundStyle(item.quantity > 0 ? .themeText : .themeSecondaryText)
                .monospacedDigit()
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(item.name))
        .accessibilityValue(accessibilityValue)
    }

    private var accessibilityValue: Text {
        item.quantity > 0
            ? Text(.setDetailCardOwnedAccessibilityValue(item.printedNumber, item.quantity))
            : Text(.setDetailCardNotOwnedAccessibilityValue(item.printedNumber))
    }
}
