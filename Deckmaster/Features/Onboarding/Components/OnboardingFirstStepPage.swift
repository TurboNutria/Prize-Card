import SwiftUI

/// After the save: where to start. Each choice closes onboarding and opens
/// its screen; scanning and sets wait for the card index.
struct OnboardingFirstStepPage: View {
    private enum Constants {
        static let spacing: CGFloat = 24
        static let rowSpacing: CGFloat = 10
        static let headerSpacing: CGFloat = 6
        static let pasteSymbol = "doc.on.clipboard"
        static let scanSymbol = "camera.viewfinder"
        static let setsSymbol = "square.grid.2x2"
    }

    let trainerName: String
    let isCatalogReady: Bool
    let canScan: Bool
    let onChoose: (OnboardingViewModel.FirstStep) -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Constants.spacing) {
                VStack(alignment: .leading, spacing: Constants.headerSpacing) {
                    Text(.onboardingFirstStepTitle(trainerName))
                        .font(.screenTitle)
                        .accessibilityAddTraits(.isHeader)
                    Text(.onboardingFirstStepSubtitle)
                        .foregroundStyle(.themeSecondaryText)
                }
                .fixedSize(horizontal: false, vertical: true)
                VStack(spacing: Constants.rowSpacing) {
                    OnboardingFirstStepRow(
                        symbol: Constants.pasteSymbol,
                        title: .onboardingFirstStepPasteTitle,
                        detail: .onboardingFirstStepPasteDetail
                    ) { onChoose(.pasteDeck) }
                    if canScan {
                        OnboardingFirstStepRow(
                            symbol: Constants.scanSymbol,
                            title: .onboardingFirstStepScanTitle,
                            detail: .onboardingFirstStepScanDetail
                        ) { onChoose(.scanCards) }
                        .disabled(!isCatalogReady)
                    }
                    OnboardingFirstStepRow(
                        symbol: Constants.setsSymbol,
                        title: .onboardingFirstStepSetsTitle,
                        detail: .onboardingFirstStepSetsDetail
                    ) { onChoose(.browseSets(latestSetID: nil)) }
                    .disabled(!isCatalogReady)
                }
            }
            .padding(.horizontal)
        }
        .scrollBounceBehavior(.basedOnSize)
    }
}
