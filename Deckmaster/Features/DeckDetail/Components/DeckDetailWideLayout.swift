import SwiftUI

/// Generic types cannot hold static stored properties.
private enum DeckDetailWideLayoutConstants {
    static let railWidth: CGFloat = 340
    static let maxRailFraction: CGFloat = 0.45
    /// About the rail's share at the narrowest wide page. Showing the
    /// sidebar narrows the page past that while this layout fades out, and
    /// a thinner rail would rewrap its text on the way.
    static let minRailWidth: CGFloat = 320
    static let columnSpacing: CGFloat = 8
    static let horizontalPadding: CGFloat = 16
    static let topPadding: CGFloat = 16
    static let bottomPadding: CGFloat = 24
}

/// The deck page with room to spare: a rail with the deck's summary, and the
/// list filling the rest of the width. Each scrolls on its own.
struct DeckDetailWideLayout<Rail: View, Cards: View>: View {
    private typealias Constants = DeckDetailWideLayoutConstants

    @ViewBuilder let rail: Rail
    @ViewBuilder let cards: Cards

    @ScaledMetric(relativeTo: .body) private var railWidth = Constants.railWidth

    var body: some View {
        TwoColumnLayout(
            leadingFraction: Constants.maxRailFraction,
            maxLeadingWidth: railWidth,
            minLeadingWidth: min(Constants.minRailWidth, railWidth),
            spacing: Constants.columnSpacing
        ) {
            ScrollView { column(rail) }
                .keepsScrollPositionInBackground()
                .wideDetailScrollEdge()
            CardGridScrollView { column(cards) }
                .wideDetailScrollEdge()
        }
    }

    private func column(_ content: some View) -> some View {
        content
            .padding(.horizontal, Constants.horizontalPadding)
            .padding(.top, Constants.topPadding)
            .padding(.bottom, Constants.bottomPadding)
    }
}
