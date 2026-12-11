import SwiftData
import SwiftUI

struct SetDetailView: View {
    private enum Constants {
        static let spacing: CGFloat = 16
        static let columnSpacing: CGFloat = 10
        static let rowSpacing: CGFloat = 14
        static let notFoundSymbol = "rectangle.stack.badge.minus"
    }

    @Query private var sets: [CatalogSet]
    @Query private var cards: [CatalogCard]
    @Query private var owned: [OwnedCard]
    @State private var filter = OwnershipFilter.all

    @AppStorage(CardGridZoom.storageKey) private var zoom = CardGridZoom.medium
    @ScaledMetric(relativeTo: .body) private var textScale = 1.0

    init(setID: String) {
        _sets = Query(filter: #Predicate<CatalogSet> { $0.setID == setID })
        _cards = Query(filter: #Predicate<CatalogCard> { $0.setID == setID }, sort: \.sortIndex)
        _owned = Query(filter: #Predicate<OwnedCard> { $0.setID == setID })
    }

    var body: some View {
        if let set = sets.first {
            let data = SetDetailViewData(set: set, cards: cards, owned: owned, filter: filter)
            ScrollView {
                VStack(alignment: .leading, spacing: Constants.spacing) {
                    SetDetailHeaderView(set: set, progress: progress(for: set), secretRareCount: data.secretRareCount)
                    Picker(.setDetailFilterPicker, selection: $filter) {
                        ForEach(OwnershipFilter.allCases) { option in
                            Text(option.title).tag(option)
                        }
                    }
                    .pickerStyle(.segmented)
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: zoom.minimumWidth(scaledBy: textScale)), spacing: Constants.columnSpacing)], spacing: Constants.rowSpacing) {
                        ForEach(data.items) { item in
                            NavigationLink(value: Route.card(id: item.id)) {
                                SetCardCell(item: item)
                            }
                            .buttonStyle(.plain)
                            .routeZoomTarget(.card(id: item.id))
                        }
                    }
                }
                .padding()
            }
            .keepsScrollPositionInBackground()
            .cardGridPinchToZoom()
            .navigationTitle(set.name)
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    CardGridOptionsMenu()
                }
            }
        } else {
            ContentUnavailableView { EmptyStateLabel(.setDetailNotFoundLabel, symbol: Constants.notFoundSymbol, tone: .neutral) }
        }
    }

    private func progress(for set: CatalogSet) -> SetProgress? {
        SetProgress.compute(owned: owned.map(\.progressEntry), officialCounts: [set.setID: set.officialCardCount])[set.setID]
    }
}
