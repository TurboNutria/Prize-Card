import SwiftUI

/// Root of an area that ships in a later milestone.
struct ComingSoonView: View {
    let title: LocalizedStringResource
    let systemImage: String
    var tone: SymbolTone = .neutral

    var body: some View {
        ContentUnavailableView {
            EmptyStateLabel(title, symbol: systemImage, tone: tone)
        } description: {
            Text(.commonComingSoonLabel)
                .foregroundStyle(.themeSecondaryText)
        }
        .navigationTitle(Text(title))
    }
}
