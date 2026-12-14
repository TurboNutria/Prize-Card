import SwiftUI

/// Back, and Skip while the tour lasts.
struct OnboardingTopBar: View {
    private enum Constants {
        static let backSymbol = "chevron.backward"
        static let minimumHeight: CGFloat = 44
    }

    let showsBack: Bool
    let showsSkip: Bool
    let onBack: () -> Void
    let onSkip: () -> Void

    var body: some View {
        HStack {
            if showsBack {
                Button(.onboardingBackButton, systemImage: Constants.backSymbol, action: onBack)
                    .labelStyle(.iconOnly)
                    .buttonBorderShape(.circle)
            }
            Spacer()
            if showsSkip {
                Button(.onboardingSkipButton, action: onSkip)
            }
        }
        .buttonStyle(.glass)
        .controlSize(.large)
        .frame(minHeight: Constants.minimumHeight)
    }
}
