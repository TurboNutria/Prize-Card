import SwiftUI

/// A deck with its hero card, or "None" when `deck` is nil; checked when chosen.
struct SignatureDeckRow: View {
    private enum Constants {
        static let avatarSide: CGFloat = 32
        static let checkSymbol = "checkmark"
    }

    let deck: Deck?
    let isSelected: Bool
    let onChoose: () -> Void

    @ScaledMetric(relativeTo: .body) private var avatarSide = Constants.avatarSide

    var body: some View {
        Button(action: onChoose) {
            HStack {
                if let deck {
                    Label {
                        Text(deck.name)
                    } icon: {
                        DeckAvatarView(cardID: deck.heroCardID, fanCardIDs: deck.fanCardIDs)
                            .frame(width: avatarSide, height: avatarSide)
                            .accessibilityHidden(true)
                    }
                } else {
                    Text(.profileSignatureDeckNoneLabel)
                }
                Spacer()
                if isSelected {
                    Image(systemName: Constants.checkSymbol)
                        .foregroundStyle(.tint)
                        .accessibilityHidden(true)
                }
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
