import SwiftUI

/// The set's logo at the top of its page. On a phone it stands between the
/// bar's buttons, where the name comes in once the logo scrolls away.
struct SetDetailLogoView: View {
    private enum Constants {
        static let height: CGFloat = 104
        /// Up into the empty middle of the bar.
        static let barOverlap: CGFloat = 44
        /// Clear of the buttons at either side.
        static let sidePadding: CGFloat = 60
        static let shadowOpacity = 0.35
        static let shadowRadius: CGFloat = 14
        static let shadowOffset: CGFloat = 8
    }

    let set: CatalogSet

    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    var body: some View {
        SetLogoView(setID: set.setID, name: set.name, logoURL: set.logoURL, isComplete: false, height: Constants.height)
            .padding(.horizontal, Constants.sidePadding)
            .shadow(color: .black.opacity(Constants.shadowOpacity), radius: Constants.shadowRadius, y: Constants.shadowOffset)
            .padding(.top, horizontalSizeClass == .compact ? -Constants.barOverlap : .zero)
            .accessibilityAddTraits(.isHeader)
    }
}
