import SwiftUI

/// The card index's download in one line under every page, so the tour
/// covers the wait. A failure offers to try again.
struct OnboardingDownloadLine: View {
    private enum Constants {
        static let spacing: CGFloat = 8
        static let barWidth: CGFloat = 72
        static let readySymbol = "checkmark.circle.fill"
        static let failedSymbol = "exclamationmark.triangle.fill"
    }

    let state: OnboardingViewModel.DownloadState
    let onRetry: () -> Void

    var body: some View {
        HStack(spacing: Constants.spacing) {
            switch state {
            case .idle:
                Text(.onboardingIndexGettingLabel)
                ProgressView()
                    .controlSize(.mini)
            case .downloading(let fraction):
                Text(.onboardingIndexGettingLabel)
                ProgressBarView(fraction: fraction)
                    .frame(width: Constants.barWidth)
                Text(fraction, format: .wholePercent)
                    .monospacedDigit()
            case .ready:
                Image(systemName: Constants.readySymbol)
                    .symbolTone(.success)
                    .drawsOnAppear()
                Text(.onboardingIndexReadyLabel)
            case .failed(let message):
                Image(systemName: Constants.failedSymbol)
                    .symbolTone(.warning)
                Text(message)
                    .lineLimit(1)
                Button(.commonTryAgainButton, action: onRetry)
                    .buttonStyle(.borderless)
            }
        }
        .font(.footnote)
        .foregroundStyle(.themeSecondaryText)
        .accessibilityElement(children: .combine)
    }
}
