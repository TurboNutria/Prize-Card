import SwiftData
import SwiftUI

/// Featured cards, the collection and binder shelf, and the set catalog by era.
struct CollectionView: View {
    private enum Constants {
        static let spacing: CGFloat = 12
        static let sectionSpacing: CGFloat = 16
        static let scanSymbol = "camera.viewfinder"
    }

    @Query(sort: \CatalogSeries.releaseDate, order: .reverse) private var series: [CatalogSeries]
    @Query(CatalogAvailabilityView.anyIndexedSet) private var indexedSets: [CatalogSet]
    @Query private var owned: [OwnedCard]
    @Environment(\.dependencies) private var dependencies
    @Environment(NavigationModel.self) private var navigation: NavigationModel?
    @State private var isScanning = false

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: Constants.spacing, pinnedViews: .sectionHeaders) {
                if !featuredCardIDs.isEmpty {
                    FeaturedCardsSection(cardIDs: featuredCardIDs)
                        .padding(.bottom, Constants.sectionSpacing)
                }
                BindersSection(
                    ownedCardCount: ownedCardCount,
                    viewModel: BinderActionsViewModel(dependencies: dependencies)
                )
                if indexedSets.isEmpty || dependencies.catalogUpdater.state != .idle {
                    CatalogAvailabilityView()
                        .glassPlate()
                }
                ForEach(series) { era in
                    if let sets = era.sets, !sets.isEmpty {
                        SeriesSetsSection(name: era.name, sets: sets, progress: progress)
                    }
                }
            }
            .padding()
        }
        .keepsScrollPositionInBackground()
        .themeBackdrop()
        .navigationTitle(.collectionRootTitle)
        #if os(iOS)
        .toolbar {
            if DataScannerView.isSupported {
                ToolbarItem(placement: .primaryAction) {
                    Button(.collectionScanButton, systemImage: Constants.scanSymbol) { isScanning = true }
                        .disabled(indexedSets.isEmpty)
                }
            }
        }
        .cancelPendingReview(when: isScanning)
        .fullScreenCover(isPresented: $isScanning) {
            ScannerView(viewModel: ScannerViewModel(dependencies: dependencies))
        }
        .onChange(of: navigation?.isScanRequested, initial: true) { _, requested in
            guard requested == true else { return }
            navigation?.isScanRequested = false
            isScanning = DataScannerView.isSupported && !indexedSets.isEmpty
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
