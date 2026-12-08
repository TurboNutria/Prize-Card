// The scanner needs a camera and VisionKit's data scanner: iPhone and iPad only.
#if os(iOS)
import SwiftData
import SwiftUI

/// The recognised card: its art to confirm at a glance, the strip as printed
/// on it, how many are owned, and the variant to add. A binder takes no
/// variant, and turns away a card it already holds.
struct ScanMatchView: View {
    private enum Constants {
        static let artWidth: CGFloat = 76
        static let spacing: CGFloat = 16
        static let titleSpacing: CGFloat = 4
        static let stripSpacing: CGFloat = 4
        static let stripSeparator = " "
        static let countSeparator = "/"
    }

    @Binding var selectedVariant: CardVariant
    let showsVariants: Bool
    let isAlreadyAdded: Bool
    let onAdd: () -> Void

    @Query private var cards: [CatalogCard]
    @Query private var owned: [OwnedCard]
    @Query private var sets: [CatalogSet]

    @ScaledMetric(relativeTo: .body) private var artWidth = Constants.artWidth

    init(cardID: String, selectedVariant: Binding<CardVariant>, showsVariants: Bool, isAlreadyAdded: Bool, onAdd: @escaping () -> Void) {
        _selectedVariant = selectedVariant
        self.showsVariants = showsVariants
        self.isAlreadyAdded = isAlreadyAdded
        self.onAdd = onAdd
        _cards = Query(filter: #Predicate<CatalogCard> { $0.cardID == cardID })
        _owned = Query(filter: #Predicate<OwnedCard> { $0.cardID == cardID })
    }

    var body: some View {
        if let card = cards.first {
            let set = sets.first { $0.setID == card.setID }
            let variants = CardVariant.displayed(available: card.variants, owned: [])
            VStack(alignment: .leading, spacing: Constants.spacing) {
                HStack(alignment: .top, spacing: Constants.spacing) {
                    CardImageView(imageBaseURL: card.imageBaseURL, cardName: card.name)
                        .frame(width: artWidth)
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: Constants.titleSpacing) {
                        Text(card.name)
                            .font(.title3.weight(.semibold))
                        if let set {
                            Text(set.name)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        HStack(spacing: Constants.stripSpacing) {
                            SetSymbolView(symbolURL: set?.symbolURL)
                            Text(strip(card: card, set: set))
                                .font(.subheadline.monospaced())
                        }
                        .foregroundStyle(.secondary)
                        Text(.scannerOwnedCountLabel(ownedCount))
                            .font(.footnote)
                            .monospacedDigit()
                            .foregroundStyle(.secondary)
                            .contentTransition(.numericText(value: Double(ownedCount)))
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                if showsVariants, variants.count > 1 {
                    Picker(.scannerVariantPicker, selection: $selectedVariant) {
                        ForEach(variants, id: \.self) { variant in
                            Text(variant.displayName).tag(variant)
                        }
                    }
                    .pickerStyle(.segmented)
                    .labelsHidden()
                }
                Button(action: onAdd) {
                    Text(isAlreadyAdded ? .scannerInBinderButton : .scannerAddButton)
                        .frame(maxWidth: .infinity)
                }
                .themedProminentButtonStyle()
                .disabled(isAlreadyAdded)
                .controlSize(.large)
            }
            .accessibilityElement(children: .contain)
        }
    }

    private var ownedCount: Int {
        owned.reduce(.zero) { $0 + $1.quantity }
    }

    /// As printed at the card's foot: "SVI 003/198". Numbers with letters
    /// ("TG01") belong to a subset, so the main set's count would be wrong.
    private func strip(card: CatalogCard, set: CatalogSet?) -> String {
        var number = card.localID
        if let count = set?.officialCardCount, count > .zero, number.allSatisfy(\.isNumber) {
            number += "\(Constants.countSeparator)\(count)"
        }
        return [set?.ptcglCode, number].compactMap(\.self).joined(separator: Constants.stripSeparator)
    }
}
#endif
