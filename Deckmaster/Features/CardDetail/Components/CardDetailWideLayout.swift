import SwiftUI

/// Generic types cannot hold static stored properties.
private enum CardDetailWideLayoutConstants {
    static let artFraction: CGFloat = 0.4
    static let columnSpacing: CGFloat = 32
    static let horizontalPadding: CGFloat = 24
    static let artVerticalPadding: CGFloat = 24
    static let detailsTopPadding: CGFloat = 24
    static let detailsBottomPadding: CGFloat = 24
    static let maxDetailsWidth: CGFloat = 720
    static let maxPageWidth: CGFloat = 1400
}

/// The card page with room to spare: the art on the left, as big as the
/// height allows and staying put, and the details scrolling beside it.
struct CardDetailWideLayout<Art: View, Details: View>: View {
    private typealias Constants = CardDetailWideLayoutConstants

    @ViewBuilder let art: Art
    @ViewBuilder let details: Details

    var body: some View {
        TwoColumnLayout(leadingFraction: Constants.artFraction, spacing: Constants.columnSpacing) {
            art
                .padding(.vertical, Constants.artVerticalPadding)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            ScrollView {
                details
                    .padding(.top, Constants.detailsTopPadding)
                    .padding(.bottom, Constants.detailsBottomPadding)
                    .frame(maxWidth: Constants.maxDetailsWidth, alignment: .leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .scrollIndicators(.hidden)
            .wideDetailScrollEdge()
            .keepsScrollPositionInBackground()
        }
        .padding(.horizontal, Constants.horizontalPadding)
        .frame(maxWidth: Constants.maxPageWidth)
        .frame(maxWidth: .infinity)
    }
}
