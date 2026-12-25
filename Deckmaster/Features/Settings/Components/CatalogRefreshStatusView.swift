import SwiftUI

struct CatalogRefreshStatusView: View {
    let state: CatalogRefreshState
    let lastUpdated: Date?

    var body: some View {
        switch state {
        case .updating(let fraction):
            ProgressView(value: fraction) {
                Text(fraction, format: .wholePercent)
                    .monospacedDigit()
                    .foregroundStyle(.themeSecondaryText)
            }
        case .failed(let message):
            Text(message)
                .foregroundStyle(.red)
        case .idle:
            Group {
                if let lastUpdated {
                    Text(.settingsLastUpdatedLabel(lastUpdated.formatted(.relative(presentation: .named))))
                } else {
                    Text(.settingsNeverUpdatedLabel)
                }
            }
            .foregroundStyle(.themeSecondaryText)
        }
    }
}
