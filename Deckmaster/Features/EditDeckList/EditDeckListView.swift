import SwiftUI

/// The list as steppers, by section, with the deck rules on top. Cards come
/// in through the card picker; swiping or stepping to zero takes them out.
struct EditDeckListView: View {
    private enum Constants {
        static let playedSymbol = "clock.arrow.circlepath"
        static let removeSymbol = "trash"
    }

    @State private var viewModel: EditDeckListViewModel
    @State private var isPickingCard = false
    @State private var isConfirmingDiscard = false
    @Environment(\.dismiss) private var dismiss

    init(viewModel: EditDeckListViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        NavigationStack {
            List {
                Group {
                    Section {
                        Text(.editDeckListCountLabel(viewModel.draft.cardCount))
                            .font(.headline)
                            .monospacedDigit()
                            .rollingNumber(viewModel.draft.cardCount)
                        DeckValidationRows(validation: viewModel.validation)
                        if viewModel.hasMatches {
                            Label(.editDeckListPlayedLabel, systemImage: Constants.playedSymbol)
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        }
                    } footer: {
                        if let saveError = viewModel.saveError {
                            Text(saveError).foregroundStyle(.red)
                        }
                    }
                    ForEach(viewModel.sections, id: \.category) { section in
                        Section(header(for: section.category, count: section.entries.reduce(0) { $0 + $1.count })) {
                            ForEach(section.entries, id: \.cardID) { entry in
                                EditDeckListRow(entry: entry, maxCopies: viewModel.maxCopies) { count in
                                    viewModel.setCount(count, of: entry.cardID)
                                }
                                .swipeActions {
                                    Button(.importReviewRemoveButton, systemImage: Constants.removeSymbol, role: .destructive) {
                                        viewModel.remove(entry.cardID)
                                    }
                                }
                            }
                        }
                    }
                }
                .themedRowBackground()
            }
            .themedGroupedList()
            .animation(.default, value: viewModel.validation.isValid)
            .animation(Motion.layout, value: viewModel.sections.flatMap { $0.entries.map(\.cardID) })
            .sensoryFeedback(.success, trigger: viewModel.validation.isValid) { wasValid, isValid in !wasValid && isValid }
            .navigationTitle(.editDeckListTitle)
            .inlineNavigationTitle()
            .toolbar {
                #if os(iOS)
                ToolbarItem(placement: .bottomBar) { addCardsButton }
                #else
                ToolbarItem(placement: .primaryAction) { addCardsButton }
                #endif
                ToolbarItem(placement: .cancellationAction) {
                    Button(.commonCancelButton) {
                        if viewModel.hasChanges { isConfirmingDiscard = true } else { dismiss() }
                    }
                    .confirmationDialog(.editDeckListDiscardTitle, isPresented: $isConfirmingDiscard) {
                        Button(.editDeckListDiscardButton, role: .destructive) { dismiss() }
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(.commonDoneButton) {
                        if viewModel.save() {
                            if viewModel.completesDeck {
                                SoundEffects.shared.play(.deck, once: "deck.\(viewModel.deckID)")
                            }
                            dismiss()
                        }
                    }
                }
            }
            .interactiveDismissDisabled(viewModel.hasChanges)
            .sheet(isPresented: $isPickingCard) {
                CardPickerView(title: .editDeckListAddButton) { picked in
                    viewModel.add(picked)
                }
            }
        }
        .sheetFrame()
    }

    private var addCardsButton: some View {
        Button(.editDeckListAddButton) { isPickingCard = true }
    }

    private func header(for category: CardCategory?, count: Int) -> LocalizedStringResource {
        switch category {
        case .pokemon: .deckDetailPokemonHeader(count)
        case .trainer: .deckDetailTrainerHeader(count)
        case .energy: .deckDetailEnergyHeader(count)
        case nil: .deckDetailOtherHeader(count)
        }
    }
}
