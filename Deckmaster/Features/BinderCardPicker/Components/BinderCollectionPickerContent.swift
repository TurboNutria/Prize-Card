import SwiftData
import SwiftUI

/// The owned cards, shown before searching, after any chosen card not owned.
/// Reads the catalog only for those.
struct BinderCollectionPickerContent: View {
    private enum Constants {
        static let emptySymbol = "rectangle.stack"
    }

    let owned: [OwnedCard]
    let binderCardIDs: Set<String>
    @Binding var selection: [CollectibleCard]

    @Query private var catalog: [CatalogCard]
    @Query private var sets: [CatalogSet]

    init(owned: [OwnedCard], binderCardIDs: Set<String>, selection: Binding<[CollectibleCard]>) {
        self.owned = owned
        self.binderCardIDs = binderCardIDs
        _selection = selection
        let cardIDs = owned.map(\.cardID) + selection.wrappedValue.map(\.cardID)
        _catalog = Query(filter: #Predicate<CatalogCard> { cardIDs.contains($0.cardID) })
    }

    var body: some View {
        let data = BinderCardPickerViewData(owned: owned, catalog: catalog, sets: sets, chosen: selection)
        if data.sections.isEmpty {
            ContentUnavailableView {
                EmptyStateLabel(.binderPickerEmptyLabel, symbol: Constants.emptySymbol, tone: .collection)
            } description: {
                Text(.binderPickerEmptyDescription)
                    .foregroundStyle(.themeSecondaryText)
            }
        } else {
            BinderCardPickerGrid(sections: data.sections, binderCardIDs: binderCardIDs, selection: $selection)
        }
    }
}
