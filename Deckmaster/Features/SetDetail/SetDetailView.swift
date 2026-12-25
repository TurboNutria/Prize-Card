import SwiftData
import SwiftUI

struct SetDetailView: View {
    private enum Constants {
        static let spacing: CGFloat = 16
        static let notFoundSymbol = "rectangle.stack.badge.minus"
    }

    @Query private var sets: [CatalogSet]
    @Query private var cards: [CatalogCard]
    @Query private var owned: [OwnedCard]
    @State private var filter = OwnershipFilter.all
    @State private var isLogoScrolledPast = false

    init(setID: String) {
        _sets = Query(filter: #Predicate<CatalogSet> { $0.setID == setID })
        _cards = Query(filter: #Predicate<CatalogCard> { $0.setID == setID }, sort: \.sortIndex)
        _owned = Query(filter: #Predicate<OwnedCard> { $0.setID == setID })
    }

    var body: some View {
        if let set = sets.first {
            let data = SetDetailViewData(set: set, cards: cards, owned: owned, filter: filter)
            let cardIDs = data.items.map(\.id)
            CardGridScrollView {
                VStack(spacing: Constants.spacing) {
                    SetDetailLogoView(set: set)
                        .reportsScrolledPast($isLogoScrolledPast)
                    VStack(spacing: Constants.spacing) {
                        SetDetailHeaderView(set: set, progress: progress(for: set), secretRareCount: data.secretRareCount)
                        Picker(.setDetailFilterPicker, selection: $filter) {
                            ForEach(OwnershipFilter.allCases) { option in
                                Text(option.title).tag(option)
                            }
                        }
                        .pickerStyle(.segmented)
                    }
                    .glassPlate()
                    LazyCardGrid {
                        ForEach(data.items) { item in
                            NavigationLink(value: Route.card(id: item.id, siblings: cardIDs)) {
                                SetCardCell(item: item)
                            }
                            .buttonStyle(.plain)
                            .routeZoomTarget(.card(id: item.id))
                        }
                    }
                }
                .padding()
            }
            .artBackdrop(set.logoURL.map(BackdropArt.setLogo), mood: .grid)
            .navigationTitle(set.name)
            .inlineNavigationTitle()
            .toolbar {
                #if os(iOS)
                // The logo spells the name until it scrolls away.
                ToolbarItem(placement: .principal) {
                    Text(set.name)
                        .font(.headline)
                        .opacity(isLogoScrolledPast ? 1 : .zero)
                        .animation(.easeInOut, value: isLogoScrolledPast)
                }
                #endif
                ToolbarItem(placement: .primaryAction) {
                    CardGridOptionsMenu()
                }
            }
        } else {
            ContentUnavailableView { EmptyStateLabel(.setDetailNotFoundLabel, symbol: Constants.notFoundSymbol, tone: .neutral) }
                .themeBackdrop(.quiet)
        }
    }

    private func progress(for set: CatalogSet) -> SetProgress? {
        SetProgress.compute(owned: owned.map(\.progressEntry), officialCounts: [set.setID: set.officialCardCount])[set.setID]
    }
}
