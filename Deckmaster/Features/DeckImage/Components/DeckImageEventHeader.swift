import SwiftUI

/// A tournament's or testing session's result beside the hero card: the
/// placing, "3rd of 200", over the record, then the event, when and where it
/// was, and the deck. Without a placing, as in a session, the record leads.
struct DeckImageEventHeader: View {
    private enum Constants {
        static let heroWidth: CGFloat = 110
        static let spacing: CGFloat = 16
        static let lineSpacing: CGFloat = 4
        static let groupSpacing: CGFloat = 2
    }

    let content: DeckImageContent
    let event: DeckImageContent.Event
    let heroImage: PlatformImage?

    var body: some View {
        HStack(alignment: .center, spacing: Constants.spacing) {
            if let heroImage {
                Image(platformImage: heroImage)
                    .resizable()
                    .scaledToFit()
                    .frame(width: Constants.heroWidth)
                    .clipShape(.rect(cornerRadius: CardImageView.Constants.largeCornerRadius / 2))
            }
            VStack(alignment: .leading, spacing: Constants.lineSpacing) {
                if let placing = event.placing {
                    Text(placing)
                        .font(.display(.largeTitle, weight: .black))
                        .monospacedDigit()
                }
                Text(content.record.recordText)
                    .font(event.placing == nil ? .display(.largeTitle, weight: .black) : .display(.title2))
                    .monospacedDigit()
                Text(event.name)
                    .font(.display(.title3, weight: .semibold))
                VStack(alignment: .leading, spacing: Constants.groupSpacing) {
                    Text(event.date.formatted(.playDay))
                    if let venue = event.venue {
                        Text(venue)
                    }
                    if let deck {
                        Text(verbatim: deck)
                    }
                }
                .font(.subheadline)
                .foregroundStyle(.secondary)
            }
        }
    }

    /// "Dragapult · Dragapult ex", leaving out an archetype the deck is named after.
    private var deck: String? {
        guard !content.name.isEmpty else { return nil }
        let archetype = content.archetypeName.flatMap { $0.localizedCaseInsensitiveCompare(content.name) == .orderedSame ? nil : $0 }
        return [content.name, archetype].compactMap(\.self).joined(separator: TextSeparator.middleDot)
    }
}
