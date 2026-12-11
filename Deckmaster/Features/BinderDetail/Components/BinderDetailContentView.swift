import SwiftData
import SwiftUI

struct BinderDetailContentView: View {
    private enum Constants {
        static let spacing: CGFloat = 20
        static let maxContentWidth: CGFloat = 900
        static let coverLimit = 4
        static let addSymbol = "plus"
        static let searchSymbol = "magnifyingglass"
        static let scanSymbol = "camera.viewfinder"
        static let moreSymbol = "ellipsis"
        static let renameSymbol = "pencil"
        static let coverSymbol = "book.closed"
        static let proxiesSymbol = "printer"
        static let sortStorageKey = "binderDetail.sortOrder"
        static let deleteSymbol = "trash"
        static let emptySymbol = "rectangle.stack.badge.plus"
    }

    let binder: Binder
    let viewModel: BinderDetailViewModel

    @Query private var catalog: [CatalogCard]
    @Query private var owned: [OwnedCard]
    @Query private var sets: [CatalogSet]
    @AppStorage(Constants.sortStorageKey) private var sort = CardSortOrder.custom
    @State private var sheet: BinderDetailSheet?
    @State private var isRenaming = false
    @State private var isConfirmingDelete = false
    @State private var isScanning = false
    @State private var headerGeometry = HeaderGeometry()
    @Environment(NavigationModel.self) private var navigation: NavigationModel?
    @Environment(\.dependencies) private var dependencies

    init(binder: Binder, viewModel: BinderDetailViewModel) {
        self.binder = binder
        self.viewModel = viewModel
        let cardIDs = (binder.cards ?? []).map(\.cardID)
        _catalog = Query(filter: #Predicate<CatalogCard> { cardIDs.contains($0.cardID) })
        _owned = Query(filter: #Predicate<OwnedCard> { cardIDs.contains($0.cardID) })
        let setIDs = Array(Set((binder.cards ?? []).map(\.setID)))
        _sets = Query(filter: #Predicate<CatalogSet> { setIDs.contains($0.setID) })
    }

    var body: some View {
        // Deleted here or on another device: the query drops it next.
        if binder.isAlive {
            page
        }
    }

    private var page: some View {
        let data = BinderDetailViewData(binder: binder, catalog: catalog, owned: owned, sets: sets, sort: sort)
        let coverCardIDs = binder.displayedCoverCardIDs
        let coverCards = coverCards(for: coverCardIDs)
        let theme = CardHue.dominant(among: coverCards.map(\.hue)).map(CardTheme.init(hue:))
        return ScrollView {
            VStack(alignment: .leading, spacing: Constants.spacing) {
                BinderDetailHeaderView(
                    name: binder.name,
                    coverCardIDs: coverCardIDs,
                    cardCount: data.items.count,
                    secondaryStyle: theme?.secondaryText ?? Color.secondary
                )
                .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).maxY } action: { [headerGeometry] in
                    headerGeometry.bottom = $0
                }
                if let actionError = viewModel.actionError {
                    Text(actionError).foregroundStyle(.red)
                }
                if data.items.isEmpty {
                    ContentUnavailableView {
                        EmptyStateLabel(.binderDetailEmptyLabel, symbol: Constants.emptySymbol, tone: .collection)
                    } description: {
                        Text(.binderDetailEmptyDescription)
                    } actions: {
                        Button(.binderDetailAddCardsButton) { sheet = .addCards }
                            .themedProminentButtonStyle()
                        if canScan {
                            Button(.binderDetailScanButton) { isScanning = true }
                        }
                    }
                } else {
                    BinderCardGrid(
                        items: data.items,
                        isReorderable: sort == .custom,
                        isCoverFull: binder.coverCardIDs.count >= Constants.coverLimit,
                        onToggleCover: { viewModel.toggleCover($0, chosen: binder.coverCardIDs) },
                        onRemove: viewModel.remove,
                        onMove: { viewModel.move($0, before: $1, in: data.items.map(\.id)) }
                    )
                }
            }
            .padding()
            .frame(maxWidth: Constants.maxContentWidth)
            .frame(maxWidth: .infinity)
        }
        .keepsScrollPositionInBackground()
        .cardGridPinchToZoom()
        .background {
            if let theme {
                BinderCoverBackdropView(imageBaseURLs: coverCards.compactMap(\.imageBaseURL), theme: theme, headerGeometry: headerGeometry)
            } else {
                Rectangle().fill(.themeGroupedBackground).ignoresSafeArea()
            }
        }
        .navigationTitle(binder.name)
        .inlineNavigationTitle()
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                addMenu
            }
            ToolbarItem(placement: .primaryAction) {
                CardGridOptionsMenu(sort: $sort)
            }
            ToolbarItem(placement: .primaryAction) {
                moreMenu(isEmpty: data.items.isEmpty)
            }
        }
        // The cover cards' colours theme the page on the classic base;
        // what it presents follows the chosen theme.
        .appTheme(.classic)
        .task(id: cardIDsToSort) {
            await viewModel.loadDetails(for: cardIDsToSort)
        }
        .sheet(item: $sheet) { sheet in
            switch sheet {
            case .addCards:
                BinderCardPickerView(binderCardIDs: Set(data.items.map(\.id))) { viewModel.add($0) }
            case .cover:
                BinderCoverPickerView(items: data.items, chosen: binder.coverCardIDs) { viewModel.setCover($0) }
            case .proxies:
                NavigationStack {
                    ProxySheetView(viewModel: ProxySheetViewModel(source: .binder(name: binder.name), cards: data.proxyCards, dependencies: dependencies))
                }
                .sheetFrame()
            }
        }
        #if os(iOS)
        .fullScreenCover(isPresented: $isScanning) {
            ScannerView(viewModel: ScannerViewModel(binderID: binder.uuid, containing: Set(binder.uniqueCardIDs), dependencies: dependencies))
        }
        #endif
        .binderNameAlert(.binderDetailRenameTitle, confirmLabel: .binderDetailRenameButton, isPresented: $isRenaming, initialName: binder.name) {
            viewModel.rename($0)
        }
        .confirmationDialog(.binderDetailDeleteTitle, isPresented: $isConfirmingDelete, titleVisibility: .visible) {
            Button(.binderDetailDeleteButton, role: .destructive) {
                if viewModel.delete() { navigation?.show(.section(.collection)) }
            }
        } message: {
            Text(.binderDetailDeleteMessage)
        }
    }

    /// While sorted, the cards whose category, which sorting groups by, hasn't arrived.
    private var cardIDsToSort: [String] {
        guard sort != .custom else { return [] }
        return catalog.filter { $0.category == nil }.map(\.cardID).sorted()
    }

    /// In cover order, leaving out cards the catalog doesn't have yet.
    private func coverCards(for cardIDs: [String]) -> [CatalogCard] {
        let byID = Dictionary(catalog.map { ($0.cardID, $0) }, uniquingKeysWith: { first, _ in first })
        return cardIDs.compactMap { byID[$0] }
    }

    private var canScan: Bool {
        #if os(iOS)
        DataScannerView.isSupported
        #else
        false
        #endif
    }

    /// Search, or the camera where there is one.
    @ViewBuilder
    private var addMenu: some View {
        if canScan {
            Menu(.binderDetailAddCardsButton, systemImage: Constants.addSymbol) {
                Button(.binderDetailSearchButton, systemImage: Constants.searchSymbol) { sheet = .addCards }
                Button(.binderDetailScanButton, systemImage: Constants.scanSymbol) { isScanning = true }
            }
        } else {
            Button(.binderDetailAddCardsButton, systemImage: Constants.addSymbol) { sheet = .addCards }
        }
    }

    private func moreMenu(isEmpty: Bool) -> some View {
        Menu(.binderDetailMoreButton, systemImage: Constants.moreSymbol) {
            Section {
                Button(.binderDetailRenameButton, systemImage: Constants.renameSymbol) { isRenaming = true }
                Button(.binderDetailCoverButton, systemImage: Constants.coverSymbol) { sheet = .cover }
                    .disabled(isEmpty)
            }
            Section {
                Button(.proxiesTitle, systemImage: Constants.proxiesSymbol) { sheet = .proxies }
                    .disabled(isEmpty)
            }
            Section {
                Button(.binderDetailDeleteButton, systemImage: Constants.deleteSymbol, role: .destructive) { isConfirmingDelete = true }
            }
        }
    }
}
