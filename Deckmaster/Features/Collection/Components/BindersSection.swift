import SwiftData
import SwiftUI

/// The binders shelf, between the featured cards and the sets. It starts on
/// the tile that opens every card you own and ends on a tile that creates a
/// binder, so the shelf is there before the first one.
struct BindersSection: View {
    private enum Constants {
        static let tileWidth: CGFloat = 110
        static let spacing: CGFloat = 12
        static let tileSpacing: CGFloat = 12
    }

    @Query(sort: [SortDescriptor(\Binder.sortOrder), SortDescriptor(\Binder.createdAt)]) private var binders: [Binder]
    @State private var isCreating = false
    @State private var viewModel: BinderActionsViewModel
    private let ownedCardCount: Int
    @Environment(NavigationModel.self) private var navigation: NavigationModel?
    @ScaledMetric(relativeTo: .body) private var tileWidth = Constants.tileWidth

    init(ownedCardCount: Int, viewModel: BinderActionsViewModel) {
        self.ownedCardCount = ownedCardCount
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Constants.spacing) {
            Text(.collectionBindersHeader)
                .font(.display(.title3, weight: .semibold))
                .accessibilityAddTraits(.isHeader)
            ScrollView(.horizontal) {
                LazyHStack(alignment: .top, spacing: Constants.tileSpacing) {
                    NavigationLink(value: Route.allCards) {
                        AllCardsTileView(cardCount: ownedCardCount, width: tileWidth)
                    }
                    .buttonStyle(.plain)
                    .routeZoomTarget(.allCards)
                    ForEach(binders) { binder in
                        NavigationLink(value: Route.binder(id: binder.uuid)) {
                            BinderTileView(binder: binder, width: tileWidth)
                        }
                        .buttonStyle(.plain)
                        .routeZoomTarget(.binder(id: binder.uuid))
                    }
                    Button { isCreating = true } label: {
                        NewBinderTileView(width: tileWidth)
                    }
                    .buttonStyle(.plain)
                }
            }
            .scrollIndicators(.hidden)
        }
        .binderNameAlert(.bindersNewTitle, confirmLabel: .bindersCreateButton, isPresented: $isCreating) { name in
            guard let binderID = viewModel.create(named: name) else { return }
            navigation?.path.append(.binder(id: binderID))
        }
        .binderActionErrorAlert($viewModel.actionError)
    }
}
