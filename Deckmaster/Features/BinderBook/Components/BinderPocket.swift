import SwiftUI

/// One pocket of a binder page: the card in its sleeve, greyed out when the
/// collection no longer has it, or an empty sleeve.
struct BinderPocket: View {
    private enum Constants {
        static let inset: CGFloat = 4
        static let cornerRadius: CGFloat = 8
        static let dash: [CGFloat] = [5, 4]
        static let lineWidth: CGFloat = 1.5
    }

    let item: BinderDetailViewData.Item?
    let lighting: BinderSleeveLighting
    let reflectionOffset: CGFloat
    let onOpen: (String) -> Void

    var body: some View {
        Group {
            if let item {
                Button { onOpen(item.id) } label: {
                    BinderCardCell(item: item)
                        .padding(Constants.inset)
                        .background(.themeSurface, in: .rect(cornerRadius: Constants.cornerRadius, style: .circular))
                }
                .buttonStyle(.plain)
            } else {
                RoundedRectangle(cornerRadius: Constants.cornerRadius, style: .circular)
                    .strokeBorder(.tertiary, style: StrokeStyle(lineWidth: Constants.lineWidth, dash: Constants.dash))
                    .accessibilityHidden(true)
            }
        }
        .aspectRatio(CardImageView.Constants.aspectRatio, contentMode: .fit)
        .overlay {
            BinderSleeveShine(
                lighting: lighting,
                cornerRadius: Constants.cornerRadius,
                reflectionOffset: reflectionOffset,
                isEmpty: item == nil
            )
        }
    }
}
