import SwiftData
import SwiftUI

/// The first catalog download and retry, wherever cards are browsed.
struct CatalogAvailabilityView: View {
    @Environment(\.dependencies) private var dependencies

    static var anyIndexedSet: FetchDescriptor<CatalogSet> {
        var descriptor = FetchDescriptor<CatalogSet>(predicate: #Predicate { $0.isIndexed })
        descriptor.fetchLimit = 1
        return descriptor
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(.onboardingCardIndexHeader)
                .font(.headline)
                .accessibilityAddTraits(.isHeader)
            switch dependencies.catalogUpdater.state {
            case .idle:
                Button(.catalogDownloadButton, action: download)
            case .updating(let fraction):
                ProgressView(value: fraction) {
                    Text(.onboardingDownloadingLabel)
                } currentValueLabel: {
                    Text(fraction, format: .wholePercent)
                        .monospacedDigit()
                }
            case .failed(let message):
                Text(message)
                Button(.commonTryAgainButton, action: download)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func download() {
        Task { await dependencies.catalogUpdater.update() }
    }
}
