import SwiftUI

/// "You went 1st | 2nd" on one line, or in a round "● ● Game 3 1st | 2nd",
/// with a dot for each game played. Tapping the chosen turn again clears
/// it: a game without it just stays out of first or second stats.
struct DeckTurnToggle: View {
    private enum Constants {
        static let optionWidth: CGFloat = 22
        static let dotSize: CGFloat = 6
    }

    let label: LocalizedStringResource
    var games: [GameRecord] = []
    @Binding var wentFirst: Bool?

    var body: some View {
        HStack(spacing: 3) {
            ForEach(games.indices, id: \.self) { index in
                Circle()
                    .fill(games[index].result == .win ? Color.green : Color.red)
                    .frame(width: Constants.dotSize, height: Constants.dotSize)
            }
            Text(label)
                .font(.footnote)
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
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
