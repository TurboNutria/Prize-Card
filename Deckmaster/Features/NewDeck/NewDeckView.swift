import SwiftUI

/// The three ways to start a deck.
struct NewDeckView: View {
    private enum Constants {
        static let emptySymbol = "plus.rectangle.on.rectangle"
        static let pasteSymbol = "doc.on.clipboard"
        static let communitySymbol = "person.2"
    }

    @State private var viewModel: NewDeckViewModel
    private let onCreated: (UUID) -> Void

    @Environment(\.dismiss) private var dismiss

    @State private var review: ImportReviewViewModel?

    /// With a pasted list, it opens on that list's import review.
    init(viewModel: NewDeckViewModel, pastedList: String? = nil, onCreated: @escaping (UUID) -> Void) {
        if let pastedList {
            viewModel.pastedText = pastedList
            _review = State(initialValue: viewModel.makeReview())
        }
        _viewModel = State(initialValue: viewModel)
        self.onCreated = onCreated
    }

    var body: some View {
        NavigationStack {
            Form {
                Group {
                    Section {
                        TextField(.newDeckNamePlaceholder, text: $viewModel.name)
                            .submitLabel(.done)
                        Picker(.newDeckFormatLabel, selection: $viewModel.format) {
                            ForEach(GameFormat.allCases, id: \.self) { format in
                                Text(format.title).tag(format)
                            }
                        }
                        DeckArchetypeLink(format: viewModel.format, archetypeID: $viewModel.archetypeID)
                    }
                    Section {
                        Button(.newDeckEmptyButton, systemImage: Constants.emptySymbol) {
                            if let id = viewModel.createEmptyDeck() { onCreated(id) }
                        }
                        NavigationLink {
                            PasteDeckListView(viewModel: viewModel, onCreated: onCreated)
                        } label: {
                            Label(.newDeckPasteLink, systemImage: Constants.pasteSymbol)
                        }
                        NavigationLink {
                            CommunityListsView(viewModel: viewModel.makeCommunityLists(), onCreated: onCreated)
                        } label: {
                            Label(.newDeckCommunityLink, systemImage: Constants.communitySymbol)
                        }
                    } header: {
                        Text(.newDeckStartFromHeader)
                    } footer: {
                        if let createError = viewModel.createError {
                            Text(createError).foregroundStyle(.red)
                        }
                    }
                }
                .themedRowBackground()
            }
            .themedGroupedList()
            .navigationTitle(.newDeckTitle)
            .inlineNavigationTitle()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(.commonCancelButton) { dismiss() }
                }
            }
            .navigationDestination(isPresented: isReviewing) {
                if let review {
                    ImportReviewView(viewModel: review, onCreated: onCreated)
                }
            }
        }
        .sheetFrame()
    }

    private var isReviewing: Binding<Bool> {
        Binding { review != nil } set: { if !$0 { review = nil } }
    }
}

#if DEBUG
#Preview(traits: .sampleData) {
    @Previewable @Environment(\.dependencies) var dependencies
    NewDeckView(viewModel: NewDeckViewModel(dependencies: dependencies)) { _ in }
}
#endif
