import SwiftUI

struct CatalogDownloadStatusView: View {
    private enum Constants {
        static let spacing: CGFloat = 8
        static let readySymbol = "checkmark.circle.fill"
        static let failedSymbol = "exclamationmark.triangle.fill"
    }

    let state: OnboardingViewModel.DownloadState
    let onRetry: () -> Void

    var body: some View {
        switch state {
        case .idle:
            ProgressView { Text(.onboardingPreparingLabel) }
        case .downloading(let fraction):
            ProgressView(value: fraction) {
                Text(.onboardingDownloadingLabel)
            } currentValueLabel: {
                Text(fraction, format: .wholePercent)
                    .monospacedDigit()
            }
        case .ready:
            Label {
                Text(.onboardingReadyLabel)
            } icon: {
                Image(systemName: Constants.readySymbol).symbolTone(.success).drawsOnAppear()
            }
        case .failed(let message):
            VStack(alignment: .leading, spacing: Constants.spacing) {
                Label {
                    Text(message)
                } icon: {
                    Image(systemName: Constants.failedSymbol)
                        .symbolTone(.warning)
                }
                Button(.commonTryAgainButton, action: onRetry)
                    .buttonStyle(.borderless)
            }
        }
    }
}
