import SwiftUI

/// The deck the trainer chose as theirs, with its hero card and record.
struct TrainerSignatureDeckRow: View {
    private enum Constants {
        static let avatarSide: CGFloat = 40
        static let textSpacing: CGFloat = 2
    }

    let deck: Deck

    @ScaledMetric(relativeTo: .body) private var avatarSide = Constants.avatarSide

    var body: some View {
        HStack {
            DeckAvatarView(cardID: deck.heroCardID, fanCardIDs: deck.fanCardIDs)
                .frame(width: avatarSide, height: avatarSide)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Constants.textSpacing) {
                Text(.profileSignatureDeckLabel)
                    .font(.caption)
                    .foregroundStyle(.themeSecondaryText)
                Text(deck.name)
            }
            Spacer()
            let record = deck.record
            if record.total > .zero {
                Text(record.recordText)
                    .monospaced()
                    .foregroundStyle(.themeSecondaryText)
            }
        }
        .accessibilityElement(children: .combine)
    }
}
