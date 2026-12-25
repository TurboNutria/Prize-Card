import SwiftUI

struct ArchetypeRefreshRow: View {
    private enum Constants {
        static let spacing: CGFloat = 6
        static let symbol = "arrow.clockwise"
    }

    let state: ArchetypeRefreshState
    let lastUpdated: Date?
    let onUpdate: () -> Void

    var body: some View {
        Button(action: onUpdate) {
            VStack(alignment: .leading, spacing: Constants.spacing) {
                Label(.archetypesRefreshButton, systemImage: Constants.symbol)
                status
                    .font(.footnote)
            }
        }
        .disabled(state == .updating)
    }

    @ViewBuilder
    private var status: some View {
        switch state {
        case .updating:
            ProgressView()
        case .failed(let message):
            Text(message).foregroundStyle(.red)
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
