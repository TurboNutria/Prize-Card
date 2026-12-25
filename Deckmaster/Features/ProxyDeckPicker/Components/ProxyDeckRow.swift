import SwiftUI

/// A deck with a tick, and its card count.
struct ProxyDeckRow: View {
    private enum Constants {
        static let selectedSymbol = "checkmark.circle.fill"
        static let unselectedSymbol = "circle"
    }

    let name: String
    let cardCount: Int
    let isSelected: Bool
    let onToggle: () -> Void

    var body: some View {
        Button(action: onToggle) {
            HStack {
                Image(systemName: isSelected ? Constants.selectedSymbol : Constants.unselectedSymbol)
                    .imageScale(.large)
                    .foregroundStyle(isSelected ? AnyShapeStyle(.tint) : AnyShapeStyle(.themeSecondaryText))
                    .accessibilityHidden(true)
                VStack(alignment: .leading) {
                    Text(name)
                    Text(.deckCardCountLabel(cardCount))
                        .font(.subheadline)
                        .foregroundStyle(.themeSecondaryText)
                        .monospacedDigit()
                }
                Spacer()
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
