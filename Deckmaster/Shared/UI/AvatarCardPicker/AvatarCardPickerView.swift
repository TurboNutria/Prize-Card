import SwiftData
import SwiftUI

/// Any card in the catalog can be the avatar: the collection shows until
/// something is typed, then the search covers every card, owned or not.
struct AvatarCardPickerView: View {
    private enum Constants {
        static let searchSymbol = "magnifyingglass"
    }

    let selectedCardID: String?
    let onChoose: (String) -> Void

    @Query private var owned: [OwnedCard]
    @State private var searchText = ""

    var body: some View {
        let query = CatalogSearchQuery(searchText)
        Group {
            if !query.isEmpty {
                AvatarCatalogSearchContent(query: query, selectedCardID: selectedCardID, onChoose: onChoose)
            } else if collectionCardIDs.isEmpty {
                ContentUnavailableView {
                    EmptyStateLabel(.profileSearchCardTitle, symbol: Constants.searchSymbol, tone: .search)
                } description: {
                    Text(.profileSearchCardDescription)
                        .foregroundStyle(.themeSecondaryText)
                }
            } else {
                AvatarCollectionContent(cardIDs: collectionCardIDs, selectedCardID: selectedCardID, onChoose: onChoose)
            }
        }
        .themeBackdrop(.quiet)
        .navigationTitle(.profileChooseCardTitle)
        .searchableAlwaysVisible(text: $searchText, prompt: Text(.profileCardSearchPrompt))
    }

    /// Owned cards, one entry per card whatever its variants, plus the current
    /// avatar so a card found by searching is still there once it's cleared.
    private var collectionCardIDs: [String] {
        var ids = Set(owned.filter { $0.quantity > 0 }.map(\.cardID))
        if let selectedCardID { ids.insert(selectedCardID) }
        return Array(ids)
    }
}
