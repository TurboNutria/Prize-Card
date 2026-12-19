#if os(iOS)
import SwiftData
import SwiftUI

/// The card stays in the tray for confirmation and for adding another copy.
struct ScanMatchView: View {
    @Bindable var viewModel: ScannerViewModel
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query private var cards: [CatalogCard]
    @Query private var owned: [OwnedCard]
    @Query private var sets: [CatalogSet]

    init(card: CollectibleCard, viewModel: ScannerViewModel) {
        self.viewModel = viewModel
        let cardID = card.cardID
        let setID = card.setID
        _cards = Query(filter: #Predicate<CatalogCard> { $0.cardID == cardID })
        _owned = Query(filter: #Predicate<OwnedCard> { $0.cardID == cardID })
        _sets = Query(filter: #Predicate<CatalogSet> { $0.setID == setID })
    }

    var body: some View {
        if let card = cards.first {
            let variants = CardVariant.displayed(available: card.variants, owned: owned.map(\.variant))
            let entry = viewModel.session.first {
                $0.card.cardID == card.cardID && $0.variant == viewModel.selectedVariant
            }
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 14) {
                    if !typeSize.isAccessibilitySize {
                        CardImageView(imageBaseURL: card.imageBaseURL, cardName: card.name)
                            .frame(width: 68)
                            .accessibilityHidden(true)
                    }
                    VStack(alignment: .leading, spacing: 4) {
                        Text(card.name)
                            .font(.sectionTitle)
                            .foregroundStyle(.themeInk)
                        if let set = sets.first {
                            Text(set.name).font(.subheadline)
                        }
                        HStack(spacing: 4) {
                            if let symbol = sets.first?.symbolURL {
                                SetSymbolView(symbolURL: symbol)
                            }
                            Text(strip(card: card, set: sets.first))
                                .font(.subheadline.monospaced().bold())
                        }
                        .foregroundStyle(.themeAccent)
                        Text(.scannerOwnedCountLabel(ownedCount))
                            .font(.footnote)
                            .monospacedDigit()
                            .foregroundStyle(.themeInk)
                    }
                }
                .accessibilityElement(children: .combine)
                if viewModel.addsCopies, variants.count > 1 {
                    let layout = typeSize.isAccessibilitySize
                        ? AnyLayout(VStackLayout(alignment: .leading))
                        : AnyLayout(HStackLayout())
                    layout {
                        Text(.scannerVariantPicker).font(.subheadline)
                        if !typeSize.isAccessibilitySize { Spacer() }
                        Picker(.scannerVariantPicker, selection: $viewModel.selectedVariant) {
                            ForEach(variants, id: \.self) { variant in
                                Text(variant.displayName).tag(variant)
                            }
                        }
                        .labelsHidden()
                        .pickerStyle(.menu)
                        .frame(minHeight: 44)
                        .accessibilityLabel(Text(.scannerVariantPicker))
                    }
                }
                actions(cardID: card.cardID, entry: entry)
            }
            .onChange(of: variants, initial: true) {
                if viewModel.addsCopies, !variants.contains(viewModel.selectedVariant), let first = variants.first {
                    viewModel.selectedVariant = first
                }
            }
        }
    }

    private func actions(cardID: String, entry: ScannerViewModel.SessionEntry?) -> some View {
        let canAdd = viewModel.canAdd(cardID)
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout()) : AnyLayout(HStackLayout())
        return layout {
            if let entry {
                Button(.scannerUndoButton, systemImage: "arrow.uturn.backward") {
                    viewModel.removeCopy(of: entry)
                }
                .buttonStyle(.bordered)
                .foregroundStyle(.themeAccent)
            }
            Button(action: viewModel.addCurrentCard) {
                Label {
                    Text(canAdd ? (entry == nil ? .scannerAddButton : .scannerAddAnotherButton) : .scannerInBinderButton)
                } icon: {
                    Image(systemName: canAdd ? "plus" : "checkmark")
                }
                .frame(maxWidth: .infinity)
            }
            .themedProminentButtonStyle()
            .disabled(!canAdd)
        }
        .controlSize(.large)
    }

    private var ownedCount: Int {
        owned.reduce(.zero) { $0 + $1.quantity }
    }

    private func strip(card: CatalogCard, set: CatalogSet?) -> String {
        let number = card.printedNumber(officialCount: set?.officialCardCount ?? 0)
        return [set?.ptcglCode, number].compactMap(\.self).joined(separator: " ")
    }
}
#endif
