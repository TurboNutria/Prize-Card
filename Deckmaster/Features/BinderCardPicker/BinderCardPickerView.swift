import SwiftData
import SwiftUI

/// Chooses cards to add to a binder: the collection until something is
/// typed, then any card in the catalog, so a binder can also be a wish list.
/// Cards already in it show as added.
struct BinderCardPickerView: View {
    let binderCardIDs: Set<String>
    let onAdd: ([CollectibleCard]) -> Void

    @Query(sort: \OwnedCard.addedAt) private var owned: [OwnedCard]
    @State private var searchText = ""
    @State private var selection: [CollectibleCard] = []
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            let query = CatalogSearchQuery(searchText)
            Group {
                if query.isEmpty {
                    BinderCollectionPickerContent(owned: owned, binderCardIDs: binderCardIDs, selection: $selection)
                } else {
                    BinderCatalogSearchContent(query: query, owned: owned, binderCardIDs: binderCardIDs, selection: $selection)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .themeBackdrop(.quiet)
            .navigationTitle(.binderPickerTitle)
            .inlineNavigationTitle()
            .searchableAlwaysVisible(text: $searchText, prompt: Text(.binderPickerSearchPrompt))
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(.commonCancelButton, role: .cancel) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(selection.isEmpty ? .binderPickerAddNoneButton : .binderPickerAddButton(selection.count), role: .confirm) {
                        onAdd(selection)
                        dismiss()
                    }
                    .disabled(selection.isEmpty)
                }
            }
        }
        .sheetFrame()
    }
}
