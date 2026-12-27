import SwiftUI

enum DeckEditorLayout {
    static let margin: CGFloat = 16
    static let controlHeight: CGFloat = 44
}

/// Existing decks and empty lists share the same editor. Keep the catalog
/// beside the draft when there is room, or open it in a separate picker.
struct EditDeckListView: View {
    private enum Constants {
        static let splitWidth: CGFloat = 640
        // Leave room for sheet insets so the Mac editor opens with both panes.
        static let macSheetMinimum = splitWidth + 80
        static let playedSymbol = "clock.arrow.circlepath"
        static let removeSymbol = "trash"
    }

    @Environment(ReviewPromptManager.self) private var reviewPrompt: ReviewPromptManager?
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @State private var viewModel: EditDeckListViewModel
    @State private var search = ""
    @State private var isPickingCard = false
    @State private var isConfirmingDiscard = false
    @Environment(\.dismiss) private var dismiss

    init(viewModel: EditDeckListViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        NavigationStack {
            GeometryReader { proxy in
                let split = proxy.size.width >= Constants.splitWidth && !dynamicTypeSize.isAccessibilitySize
                HStack(spacing: 0) {
                    if split {
                        DeckCardBrowser(viewModel: viewModel, search: $search)
                            .frame(width: proxy.size.width * 0.49)
                        Divider()
                    }
                    deckList(split: split)
                }
                .themeBackdrop(.quiet)
                .toolbar {
                    if !split {
                        #if os(iOS)
                        ToolbarItem(placement: .bottomBar) { addCardsButton }
                        #else
                        ToolbarItem(placement: .primaryAction) { addCardsButton }
                        #endif
                    }
                }
            }
            .navigationTitle(.editDeckListTitle)
            .inlineNavigationTitle()
            .toolbar {
                ToolbarItem(placement: .automatic) {
                    Button(.quickLogUndoButton, systemImage: "arrow.uturn.backward") {
                        viewModel.undo()
                    }
                    .disabled(!viewModel.canUndo)
                }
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
                            if viewModel.hasChanges, viewModel.validation.isValid {
                                reviewPrompt?.completedTask()
                            }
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
                CardPickerView(title: .editDeckListAddButton, initialQuery: search) { picked in
                    viewModel.add(picked)
                }
            }
        }
        #if os(macOS)
        .frame(
            minWidth: dynamicTypeSize.isAccessibilitySize ? 480 : Constants.macSheetMinimum,
            idealWidth: 940,
            minHeight: 500,
            idealHeight: 700
        )
        #else
        .presentationSizing(.page)
        .scrollDismissesKeyboard(.immediately)
        #endif
    }

    private func deckList(split: Bool) -> some View {
        List {
            Group {
                Section {
                    if !split { countLabel }
                    DeckValidationRows(validation: viewModel.validation)
                    if viewModel.hasMatches {
                        Label(.editDeckListPlayedLabel, systemImage: Constants.playedSymbol)
                            .font(.footnote)
                            .foregroundStyle(.themeSecondaryText)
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
        .scrollContentBackground(.hidden)
        .contentMargins(.horizontal, split ? DeckEditorLayout.margin : nil, for: .scrollContent)
        .contentMargins(.top, split ? 0 : nil, for: .scrollContent)
        .animation(.default, value: viewModel.validation.isValid)
        .animation(Motion.layout, value: viewModel.sections.flatMap { $0.entries.map(\.cardID) })
        .sensoryFeedback(.success, trigger: viewModel.validation.isValid) { wasValid, isValid in !wasValid && isValid }
        .safeAreaBar(edge: .top, spacing: 0) {
            if split {
                countLabel
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .frame(minHeight: DeckEditorLayout.controlHeight)
                    .padding(DeckEditorLayout.margin)
            }
        }
        .dropDestination(for: String.self) { items, _ in
            guard let token = items.first else { return }
            viewModel.acceptDrop(token)
        }
    }

    private var countLabel: some View {
        Text(.editDeckListCountLabel(viewModel.draft.cardCount))
            .font(.headline)
            .monospacedDigit()
            .rollingNumber(viewModel.draft.cardCount)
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
