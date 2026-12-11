import SwiftUI

struct DeckSidebarRow: View {
    private enum Constants {
        static let avatarSide: CGFloat = 32
        static let textSpacing: CGFloat = 2
    }

    let deck: Deck

    @ScaledMetric(relativeTo: .body) private var avatarSide = Constants.avatarSide
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        // A Label, so the name and the separator under it line up with "All decks" above.
        Label {
            // At accessibility sizes the record has no room beside the name,
            // and would draw over the summary: it goes under it instead.
            if dynamicTypeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: Constants.textSpacing) {
                    details
                    record
                }
            } else {
                HStack {
                    details
                    Spacer()
                    record
                }
            }
        } icon: {
            DeckAvatarView(cardID: deck.heroCardID, fanCardIDs: deck.fanCardIDs)
                .frame(width: avatarSide, height: avatarSide)
                .accessibilityHidden(true)
        }
        .accessibilityElement(children: .combine)
    }

    private var details: some View {
        VStack(alignment: .leading, spacing: Constants.textSpacing) {
            Text(deck.name)
            Text(deck.summaryText)
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
    }

    @ViewBuilder private var record: some View {
        let record = deck.record
        if record.total > .zero {
            Text(record.recordText)
                .font(.subheadline.monospaced())
                .foregroundStyle(.secondary)
        }
    }
}
