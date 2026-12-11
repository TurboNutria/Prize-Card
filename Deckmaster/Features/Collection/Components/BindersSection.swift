import SwiftData
import SwiftUI

/// A scrollable shelf with a creation action in its header.
struct BindersSection: View {
    private enum Constants {
        static let tileWidth: CGFloat = 110
        static let spacing: CGFloat = 12
        static let tileSpacing: CGFloat = 12
    }

    let ownedCardCount: Int

    @Query(sort: [SortDescriptor(\Binder.sortOrder), SortDescriptor(\Binder.createdAt)]) private var binders: [Binder]
    @State private var isCreating = false
    @State private var viewModel: BinderActionsViewModel
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(NavigationModel.self) private var navigation: NavigationModel?
    @ScaledMetric(relativeTo: .body) private var tileWidth = Constants.tileWidth

    init(ownedCardCount: Int, viewModel: BinderActionsViewModel) {
        self.ownedCardCount = ownedCardCount
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Constants.spacing) {
            header
            ScrollView(.horizontal) {
                LazyHStack(alignment: .top, spacing: Constants.tileSpacing) {
                    NavigationLink(value: Route.allCards) {
                        AllCardsTileView(cardCount: ownedCardCount, width: tileWidth)
                    }
                    .buttonStyle(.plain)
                    ForEach(binders) { binder in
                        NavigationLink(value: Route.binder(id: binder.uuid)) {
                            BinderTileView(binder: binder, width: tileWidth)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .scrollIndicators(.hidden)
            if binders.isEmpty {
                Text(.collectionBindersEmptyLabel)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .binderNameAlert(.bindersNewTitle, confirmLabel: .bindersCreateButton, isPresented: $isCreating) { name in
            guard let binderID = viewModel.create(named: name) else { return }
            navigation?.path.append(.binder(id: binderID))
        }
        .binderActionErrorAlert($viewModel.actionError)
    }

    private var header: some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Constants.spacing))
            : AnyLayout(HStackLayout(spacing: Constants.spacing))
        return layout {
            Text(.collectionBindersHeader)
                .font(.display(.title3, weight: .semibold))
                .accessibilityAddTraits(.isHeader)
                .frame(maxWidth: .infinity, alignment: .leading)
            Button(.sidebarNewBinderButton) { isCreating = true }
                .buttonStyle(.glass)
        }
    }
}
