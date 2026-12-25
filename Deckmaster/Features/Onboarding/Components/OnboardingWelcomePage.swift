import SwiftUI

struct OnboardingWelcomePage: View {
    private enum Constants {
        static let spacing: CGFloat = 36
        static let textSpacing: CGFloat = 12
    }

    let isActive: Bool

    var body: some View {
        VStack(spacing: Constants.spacing) {
            OnboardingHeroFan(isActive: isActive)
            VStack(spacing: Constants.textSpacing) {
                Text(.onboardingWelcomeTitle)
                    .font(.display(.largeTitle, weight: .heavy))
                    .accessibilityAddTraits(.isHeader)
                Text(.onboardingWelcomeSubtitle)
                    .font(.title3)
                    .foregroundStyle(.themeSecondaryText)
            }
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
