import SwiftData
import SwiftUI

/// The Search tab: every card in the catalog, by name, set, or code and
/// number, filtered to the ones owned or missing.
struct CardSearchView: View {
    @Query(CatalogAvailabilityView.anyIndexedSet) private var indexedSets: [CatalogSet]
    @Environment(NavigationModel.self) private var navigation: NavigationModel?
    @FocusState private var isSearchFocused: Bool
    @State private var searchText = ""
    @State private var searchFilter = OwnershipFilter.all

    var body: some View {
        let query = CatalogSearchQuery(searchText)
        Group {
            if indexedSets.isEmpty {
                CatalogAvailabilityView()
                    .padding()
            } else if query.isEmpty {
                ContentUnavailableView {
                    EmptyStateLabel(.searchPromptTitle) { FirstUseIllustration(.loupe) }
                } description: {
                    Text(.searchPromptDescription)
                        .foregroundStyle(.themeSecondaryText)
                }
            } else {
                SearchView(query: query, filter: $searchFilter)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .themeBackdrop(.quiet)
        #if os(iOS)
        .safeAreaInset(edge: .top, spacing: .zero) {
            SearchScopePicker(filter: $searchFilter)
        }
        #endif
        .navigationTitle(.sidebarSearchLink)
        .searchable(text: $searchText, prompt: Text(.collectionSearchPrompt))
        .searchFocused($isSearchFocused)
        // Opening the page, or asking to search cards again while it's open,
        // puts the cursor in the field.
        .onChange(of: navigation?.searchRequests, initial: true) { isSearchFocused = true }
        #if os(macOS)
        .searchScopes($searchFilter, activation: .onSearchPresentation) {
            ForEach(OwnershipFilter.allCases) { option in
                Text(option.title).tag(option)
            }
        }
        #endif
    }
}
