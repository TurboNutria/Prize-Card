import SwiftUI

/// Generic types cannot hold static stored properties.
private enum GlassColumnsPageConstants {
    static let leadingWidth: CGFloat = 360
    static let maxLeadingFraction: CGFloat = 0.45
    static let columnSpacing: CGFloat = 8
    static let sectionSpacing: CGFloat = 32
    static let horizontalPadding: CGFloat = 16
    static let topPadding: CGFloat = 16
    static let bottomPadding: CGFloat = 24
    /// Rows past this stop being readable as one line.
    static let maxTrailingWidth: CGFloat = 760
}

/// A `GlassPage` in two columns, for a wide page: a rail of leading
/// sections and the trailing ones beside it, each scrolling on its own.
struct GlassColumnsPage<Leading: View, Trailing: View>: View {
    private typealias Constants = GlassColumnsPageConstants

    @ViewBuilder let leading: Leading
    @ViewBuilder let trailing: Trailing

    @ScaledMetric(relativeTo: .body) private var leadingWidth = Constants.leadingWidth

    var body: some View {
        TwoColumnLayout(leadingFraction: Constants.maxLeadingFraction, maxLeadingWidth: leadingWidth, spacing: Constants.columnSpacing) {
            column(maxWidth: .infinity) { leading }
            column(maxWidth: Constants.maxTrailingWidth) { trailing }
        }
        .background(.themeGroupedBackground)
    }

    private func column(maxWidth: CGFloat, @ViewBuilder _ content: () -> some View) -> some View {
        ScrollView {
            GlassEffectContainer {
                LazyVStack(spacing: Constants.sectionSpacing) {
                    content()
                }
                .padding(.horizontal, Constants.horizontalPadding)
                .padding(.top, Constants.topPadding)
                .padding(.bottom, Constants.bottomPadding)
                .frame(maxWidth: maxWidth)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .keepsScrollPositionInBackground()
    }
}
