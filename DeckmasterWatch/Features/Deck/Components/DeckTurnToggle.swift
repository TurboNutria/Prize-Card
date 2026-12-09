import SwiftUI

/// "You went 1st | 2nd" on one line; tapping the chosen one again clears it.
/// Optional: a match without it just stays out of first or second stats.
struct DeckTurnToggle: View {
    private enum Constants {
        static let optionWidth: CGFloat = 26
    }

    @Binding var wentFirst: Bool?

    var body: some View {
        HStack(spacing: 4) {
            Text(.deckTurnLabel)
                .font(.footnote)
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            Spacer(minLength: 0)
            option(.deckFirstOption, value: true)
            option(.deckSecondOption, value: false)
        }
        .accessibilityElement(children: .contain)
    }

    private func option(_ title: LocalizedStringResource, value: Bool) -> some View {
        let isOn = wentFirst == value
        return Button {
            wentFirst = isOn ? nil : value
        } label: {
            Text(title)
                .lineLimit(1)
                .frame(minWidth: Constants.optionWidth)
        }
        .buttonStyle(PillButtonStyle(isSelected: isOn))
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}
