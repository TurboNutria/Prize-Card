import SwiftData
import SwiftUI

struct AllCardsContentView: View {
    private enum Constants {
        static let sectionSpacing: CGFloat = 24
        static let sortStorageKey = "allCards.sortOrder"
        static let emptySymbol = "rectangle.stack.badge.plus"
        static let sortOptions: [CardSortOrder] = [.set, .name]
    }

    let owned: [OwnedCard]
    let viewModel: AllCardsViewModel

    @Query private var catalog: [CatalogCard]
    @Query private var sets: [CatalogSet]
    @AppStorage(Constants.sortStorageKey) private var sort = CardSortOrder.set

    init(owned: [OwnedCard], viewModel: AllCardsViewModel) {
        self.owned = owned
        self.viewModel = viewModel
        let cardIDs = Array(Set(owned.map(\.cardID)))
        _catalog = Query(filter: #Predicate<CatalogCard> { cardIDs.contains($0.cardID) })
        let setIDs = Array(Set(owned.map(\.setID)))
        _sets = Query(filter: #Predicate<CatalogSet> { setIDs.contains($0.setID) })
    }

    var body: some View {
        let data = AllCardsViewData(owned: owned, catalog: catalog, sets: sets, sort: sort)
        Group {
            if data.sections.isEmpty {
                ContentUnavailableView {
                    EmptyStateLabel(.allCardsEmptyLabel, symbol: Constants.emptySymbol, tone: .collection)
                } description: {
                    Text(.allCardsEmptyDescription)
                }
            } else {
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: Constants.sectionSpacing) {
                        ForEach(data.sections) { section in
                            AllCardsSectionView(section: section)
                        }
                    }
                    .padding()
                }
                .keepsScrollPositionInBackground()
                .cardGridPinchToZoom()
            }
        }
        .navigationTitle(.allCardsTitle)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                CardGridOptionsMenu(sort: $sort, sortOptions: Constants.sortOptions)
            }
        }
        .task(id: cardIDsToSort) {
            await viewModel.loadDetails(for: cardIDsToSort)
        }
    }

    /// Sorted by name, the cards whose category, which the sections group by, hasn't arrived.
    private var cardIDsToSort: [String] {
        guard sort == .name else { return [] }
        return catalog.filter { $0.category == nil }.map(\.cardID).sorted()
    }
}
