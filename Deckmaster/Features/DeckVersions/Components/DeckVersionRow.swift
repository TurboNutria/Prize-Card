import SwiftUI

/// "v3 · Current", when it was saved, its matches and how many cards changed.
struct DeckVersionRow: View {
    private enum Constants {
        static let textSpacing: CGFloat = 2
    }

    let version: DeckVersion
    let isCurrent: Bool
    let changeCount: Int

    var body: some View {
        VStack(alignment: .leading, spacing: Constants.textSpacing) {
            Text(title)
                .font(.headline)
            Text(subtitle)
                .font(.subheadline)
                .foregroundStyle(.themeSecondaryText)
        }
        .accessibilityElement(children: .combine)
    }

    private var title: String {
        var parts = [String(localized: .deckDetailVersionLabel(version.number))]
        if isCurrent { parts.append(String(localized: .deckVersionsCurrentLabel)) }
        return parts.joined(separator: TextSeparator.middleDot)
    }

    private var subtitle: String {
        [
            version.createdAt.formatted(date: .abbreviated, time: .omitted),
            String(localized: .deckVersionsMatchCountLabel(version.matchCount)),
            String(localized: version.number == 1 ? .deckVersionsFirstLabel : .deckVersionsChangeCountLabel(changeCount)),
        ].joined(separator: TextSeparator.middleDot)
    }
}
