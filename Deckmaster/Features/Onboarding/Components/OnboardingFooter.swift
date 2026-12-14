import SwiftUI

/// Under each page: the download, where the trainer is, and the way on.
/// Stacked on narrow windows, in one row on wide ones.
struct OnboardingFooter: View {
    private enum Constants {
        static let spacing: CGFloat = 16
        static let wideButtonWidth: CGFloat = 220
    }

    let step: OnboardingViewModel.Step
    let downloadState: OnboardingViewModel.DownloadState
    let buttonTitle: LocalizedStringResource
    let isEnabled: Bool
    let isWide: Bool
    let onRetry: () -> Void
    let onContinue: () -> Void

    var body: some View {
        if isWide {
            HStack(spacing: Constants.spacing) {
                OnboardingDownloadLine(state: downloadState, onRetry: onRetry)
                    .frame(maxWidth: .infinity, alignment: .leading)
                OnboardingPageDots(current: step)
                button
                    .frame(width: Constants.wideButtonWidth)
                    .frame(maxWidth: .infinity, alignment: .trailing)
            }
        } else {
            VStack(spacing: Constants.spacing) {
                OnboardingDownloadLine(state: downloadState, onRetry: onRetry)
                OnboardingPageDots(current: step)
                button
            }
        }
    }

    private var button: some View {
        Button(action: onContinue) {
            Text(buttonTitle)
                .font(.headline)
                .frame(maxWidth: .infinity)
        }
        .controlSize(.extraLarge)
        .themedProminentButtonStyle()
        .disabled(!isEnabled)
        .keyboardShortcut(.defaultAction)
    }
}
