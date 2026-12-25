import SwiftUI

/// What an import would create: the deck rules, the lines that need a look,
/// and the ones that matched. Any line can be swiped away.
struct ImportReviewView: View {
    private enum Constants {
        static let removeSymbol = "trash"
        static let failedSymbol = "exclamationmark.triangle"
    }

    @State private var viewModel: ImportReviewViewModel
    @State private var choosingFor: ImportReviewLine?
    private let onCreated: (UUID) -> Void

    init(viewModel: ImportReviewViewModel, onCreated: @escaping (UUID) -> Void) {
        _viewModel = State(initialValue: viewModel)
        self.onCreated = onCreated
    }

    var body: some View {
        List {
            if viewModel.state == .loaded {
                content
                    .themedRowBackground()
            }
        }
        .themedGroupedList()
        .scrollLocked(when: viewModel.state != .loaded)
        .overlay { overlay }
        .navigationTitle(.importReviewTitle)
        .inlineNavigationTitle()
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button(.importReviewCreateButton) {
                    if let id = viewModel.create() {
                        SoundEffects.shared.play(.shuffle)
                        onCreated(id)
                    }
                }
                .disabled(!viewModel.canCreate)
            }
        }
        .task { await viewModel.load() }
        .sheet(item: $choosingFor) { line in
            CardPickerView(title: .importReviewChooseCardTitle, initialQuery: line.resolved.line.name) { picked in
                viewModel.choose(picked, for: line)
            }
        }
    }

    @ViewBuilder
    private var content: some View {
        Section {
            Text(verbatim: [String(localized: .deckCardCountLabel(viewModel.cardCount)), String(localized: viewModel.format.title)]
                .joined(separator: TextSeparator.middleDot))
                .font(.headline)
            DeckValidationRows(validation: viewModel.validation)
        } footer: {
            if let createError = viewModel.createError {
                Text(createError).foregroundStyle(.red)
            }
        }
        let needsALook = viewModel.linesNeedingALook
        if !needsALook.isEmpty || !viewModel.unreadableLines.isEmpty {
            Section {
                ForEach(needsALook) { line in
                    Button {
                        choosingFor = line
                    } label: {
                        ImportLineRow(line: line)
                    }
                    .tint(ThemeColor.themeText)
                    .swipeActions { removeButton(line) }
                }
                ForEach(viewModel.unreadableLines, id: \.lineNumber) { line in
                    UnreadableLineRow(line: line)
                }
            } header: {
                Text(.importReviewNeedsALookHeader(needsALook.count + viewModel.unreadableLines.count))
            } footer: {
                Text(.importReviewChooseCardFooter)
            }
        }
        let matched = viewModel.matchedLines
        if !matched.isEmpty {
            Section(.importReviewMatchedHeader(matched.count)) {
                ForEach(matched) { line in
                    ImportLineRow(line: line)
                        .swipeActions { removeButton(line) }
                }
            }
        }
    }

    private func removeButton(_ line: ImportReviewLine) -> some View {
        Button(.importReviewRemoveButton, systemImage: Constants.removeSymbol, role: .destructive) {
            viewModel.remove(line)
        }
    }

    @ViewBuilder
    private var overlay: some View {
        switch viewModel.state {
        case .idle, .loading:
            ProgressView(.importReviewLoadingLabel)
        case .failed(let message):
            ContentUnavailableView {
                EmptyStateLabel(.importReviewFailedLabel, symbol: Constants.failedSymbol, tone: .danger)
            } description: {
                Text(message)
                    .foregroundStyle(.themeSecondaryText)
            } actions: {
                Button(.commonTryAgainButton) {
                    Task { await viewModel.load() }
                }
            }
        case .loaded:
            EmptyView()
        }
    }
}
