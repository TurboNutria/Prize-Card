import SwiftUI

/// "None" or "Not noted": leaves the archetype empty.
struct ArchetypeNoneRow: View {
    private enum Constants {
        static let symbol = "circle.slash"
        static let selectedSymbol = "checkmark"
        static let iconSide: CGFloat = 32
    }

    let title: LocalizedStringResource
    let isSelected: Bool

    @ScaledMetric(relativeTo: .body) private var iconSide = Constants.iconSide

    var body: some View {
        HStack {
            Image(systemName: Constants.symbol)
                .foregroundStyle(.themeSecondaryText)
                .frame(width: iconSide)
                .accessibilityHidden(true)
            Text(title)
                .foregroundStyle(.themeText)
            Spacer()
            if isSelected {
                Image(systemName: Constants.selectedSymbol)
                    .foregroundStyle(.themeHighlight)
                    .accessibilityHidden(true)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
