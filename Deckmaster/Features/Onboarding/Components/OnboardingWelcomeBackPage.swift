import SwiftUI

/// A trainer card came from iCloud during the tour: someone who has used
/// Prize Card before can go straight in.
struct OnboardingWelcomeBackPage: View {
    private enum Constants {
        static let spacing: CGFloat = 22
        static let textSpacing: CGFloat = 10
        static let avatarSide: CGFloat = 128
    }

    let name: String
    let avatar: TrainerAvatar
    let downloadState: OnboardingViewModel.DownloadState
    let onRetry: () -> Void

    var body: some View {
        VStack(spacing: Constants.spacing) {
            TrainerAvatarView(avatar: avatar)
                .frame(width: Constants.avatarSide, height: Constants.avatarSide)
            VStack(spacing: Constants.textSpacing) {
                Text(.onboardingWelcomeBackTitle(name))
                    .font(.screenTitle)
                    .accessibilityAddTraits(.isHeader)
                Text(.onboardingWelcomeBackMessage)
                    .foregroundStyle(.themeSecondaryText)
            }
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            OnboardingDownloadLine(state: downloadState, onRetry: onRetry)
        }
        .padding(.horizontal)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
