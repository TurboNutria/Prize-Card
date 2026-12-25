import SwiftUI

/// Finds a card in the whole catalog by name, or by "code number" as printed
/// on it ("TWM 128"). Used to add cards and to replace one with another.
struct CardPickerView: View {
    private enum Constants {
        static let promptSymbol = "magnifyingglass"
    }

    let title: LocalizedStringResource
    let onPick: (PickedCard) -> Void

    @State private var searchText: String
    @FocusState private var isSearchFocused: Bool
    @Environment(\.dismiss) private var dismiss

    init(title: LocalizedStringResource, initialQuery: String = "", onPick: @escaping (PickedCard) -> Void) {
        self.title = title
        self.onPick = onPick
        _searchText = State(initialValue: initialQuery)
    }

    var body: some View {
        NavigationStack {
            let query = CatalogSearchQuery(searchText)
            Group {
                if query.isEmpty {
                    ContentUnavailableView {
                        EmptyStateLabel(.cardPickerPromptLabel, symbol: Constants.promptSymbol, tone: .search)
                    } description: {
                        Text(.cardPickerPromptDescription)
                            .foregroundStyle(.themeSecondaryText)
                    }
                } else {
                    CardPickerResultsView(query: query) { picked in
                        onPick(picked)
                        dismiss()
                    }
                }
            }
            .themeBackdrop(.quiet)
            .searchableAlwaysVisible(text: $searchText, prompt: Text(.collectionSearchPrompt))
            .searchFocused($isSearchFocused)
            .navigationTitle(title)
            .inlineNavigationTitle()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(.commonCancelButton) { dismiss() }
                }
            }
            .onAppear { isSearchFocused = true }
        }
        .sheetFrame()
    }
}
