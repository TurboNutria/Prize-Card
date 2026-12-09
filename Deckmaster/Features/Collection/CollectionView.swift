import SwiftData
import SwiftUI

/// "All sets": featured cards, the binders, the way into every card you own,
/// then every era with its sets. Searching
/// replaces the content with results from the whole catalog.
struct CollectionView: View {
    private enum Constants {
        static let sectionSpacing: CGFloat = 28
        static let scanSymbol = "camera.viewfinder"
    }

    @Query(sort: \CatalogSeries.releaseDate, order: .reverse) private var series: [CatalogSeries]
    @Query private var owned: [OwnedCard]
    @Environment(\.dependencies) private var dependencies
    @Environment(NavigationModel.self) private var navigation: NavigationModel?
    @FocusState private var isSearchFocused: Bool
    @State private var searchText = ""
    @State private var isScanning = false
    @State private var searchFilter = OwnershipFilter.all

    var body: some View {
        let query = CatalogSearchQuery(searchText)
        Group {
            if query.isEmpty {
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: Constants.sectionSpacing) {
                        if !featuredCardIDs.isEmpty {
                            FeaturedCardsSection(cardIDs: featuredCardIDs)
                        }
                        BindersSection(viewModel: BinderActionsViewModel(dependencies: dependencies))
                        NavigationLink(value: Route.allCards) {
                            AllCardsTileView(cardCount: ownedCardCount)
                        }
                        .buttonStyle(.plain)
                        ForEach(series) { era in
                            if let sets = era.sets, !sets.isEmpty {
                                SeriesSetsSection(name: era.name, sets: sets, progress: progress)
                            }
                        }
                    }
                    .padding()
                }
                .keepsScrollPositionInBackground()
                .background(.themeGroupedBackground)
            } else {
                SearchView(query: query, filter: searchFilter)
            }
        }
        #if os(iOS)
        .safeAreaInset(edge: .top, spacing: .zero) {
            SearchScopePicker(filter: $searchFilter)
        }
        #endif
        .navigationTitle(.collectionRootTitle)
        #if os(iOS)
        .toolbar {
            if DataScannerView.isSupported {
                ToolbarItem(placement: .primaryAction) {
                    Button(.collectionScanButton, systemImage: Constants.scanSymbol) { isScanning = true }
                }
            }
        }
        .fullScreenCover(isPresented: $isScanning) {
            ScannerView(viewModel: ScannerViewModel(dependencies: dependencies))
        }
        #endif
        .searchable(text: $searchText, prompt: Text(.collectionSearchPrompt))
        .searchFocused($isSearchFocused)
        .onChange(of: navigation?.searchRequests) { isSearchFocused = true }
        #if os(macOS)
        .searchScopes($searchFilter, activation: .onSearchPresentation) {
            ForEach(OwnershipFilter.allCases) { option in
                Text(option.title).tag(option)
            }
        }
        #endif
    }

    private var featuredCardIDs: [String] {
        var seen = Set<String>()
        return owned.filter { $0.isFeatured && seen.insert($0.cardID).inserted }.map(\.cardID)
    }

    /// Different printings, as the All cards page shows them.
    private var ownedCardCount: Int {
        Set(owned.filter { $0.quantity > 0 }.map(\.cardID)).count
    }

    private var progress: [String: SetProgress] {
        let counts = series.flatMap { $0.sets ?? [] }.map { ($0.setID, $0.officialCardCount) }
        return SetProgress.compute(
            owned: owned.map(\.progressEntry),
            officialCounts: Dictionary(counts, uniquingKeysWith: { first, _ in first })
        )
    }
}
