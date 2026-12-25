import SwiftUI

/// The card's name over "151 · 133/165 · Common", on glass.
struct CardDetailTitleView: View {
    private enum Constants {
        static let spacing: CGFloat = 10
    }

    let card: CatalogCard
    let set: CatalogSet?
    let theme: CardTheme
    var alignment: HorizontalAlignment = .center
    var font: Font = .title2.bold()

    var body: some View {
        VStack(alignment: alignment, spacing: Constants.spacing) {
            Text(card.name)
                .font(font)
            Text(subtitle)
                .font(.subheadline)
                .monospacedDigit()
                .foregroundStyle(theme.secondaryText)
        }
        .multilineTextAlignment(alignment == .leading ? .leading : .center)
        .frame(maxWidth: .infinity, alignment: Alignment(horizontal: alignment, vertical: .center))
        .glassPlate()
    }

    private var subtitle: String {
        var parts: [String] = []
        if let set { parts.append(set.name) }
        parts.append(card.printedNumber(officialCount: set?.officialCardCount ?? .zero))
        if let rarity = card.rarity { parts.append(rarity) }
        return parts.joined(separator: TextSeparator.middleDot)
    }
}
