import SwiftUI

/// Explains when the card avatar becomes available and what the catalog covers.
struct CatalogIndexFooter: View {
    private enum Constants {
        static let spacing: CGFloat = 4
    }

    let isReady: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: Constants.spacing) {
            if !isReady {
                Text(.onboardingCardIndexWaitFooter)
            }
            Text(.onboardingCardIndexFooter)
        }
    }
}
