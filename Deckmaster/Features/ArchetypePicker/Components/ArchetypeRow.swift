import SwiftUI

struct ArchetypeRow: View {
    private enum Constants {
        static let iconSide: CGFloat = 32
        static let selectedSymbol = "checkmark"
    }

    let choice: ArchetypeChoice
    let isSelected: Bool

    @ScaledMetric(relativeTo: .body) private var iconSide = Constants.iconSide

    var body: some View {
        HStack {
            ArchetypeIconView(name: choice.name, iconCardID: choice.iconCardID)
                .frame(width: iconSide, height: iconSide)
                .accessibilityHidden(true)
            Text(choice.name)
                .foregroundStyle(.themeText)
            Spacer()
            detail
                .font(.subheadline)
                .monospacedDigit()
                .foregroundStyle(.themeSecondaryText)
            if isSelected {
                Image(systemName: Constants.selectedSymbol)
                    .foregroundStyle(.themeHighlight)
                    .accessibilityHidden(true)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    @ViewBuilder
    private var detail: some View {
        if let matchCount = choice.matchCount {
            Text(.commonMatchCountLabel(matchCount))
        } else if let playerCount = choice.playerCount, playerCount > 0 {
            Text(.commonPlayerCountLabel(playerCount))
        }
    }
}
