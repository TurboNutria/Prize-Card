#if os(iOS)
import SwiftData
import SwiftUI

/// The open binder: its name and where you are along the top, the spread
/// below, turned by swiping a page over the spine. Pages follow the binder's
/// own order, so moving a card there moves it between pages. Tapping a card
/// opens it.
struct BinderBookContentView: View {
    private enum Constants {
        static let headerSpacing: CGFloat = 12
        static let headerPadding: CGFloat = 16
        static let closeSymbol = "xmark"
        /// The shadow where the pages meet the spine.
        static let spineWidth: CGFloat = 36
        static let spineOpacity = 0.35
    }

    /// The card opened from a pocket.
    private struct OpenCard: Identifiable {
        let id: String
    }

    let binder: Binder

    @Query private var catalog: [CatalogCard]
    @Query private var owned: [OwnedCard]
    @State private var spread = 0
    @State private var openCard: OpenCard?
    @State private var returnCard = ReturnCard()
    @State private var sleeveLighting = BinderSleeveLighting()
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var scenePhase

    private var tracksSleeveTilt: Bool {
        !reduceMotion && scenePhase == .active && openCard == nil
    }

    init(binder: Binder) {
        self.binder = binder
        let cardIDs = (binder.cards ?? []).map(\.cardID)
        _catalog = Query(filter: #Predicate<CatalogCard> { cardIDs.contains($0.cardID) })
        _owned = Query(filter: #Predicate<OwnedCard> { cardIDs.contains($0.cardID) })
    }

    var body: some View {
        let items = BinderDetailViewData(binder: binder, catalog: catalog, owned: owned).items
        let pages = BinderPages.pages(of: items)
        VStack(spacing: 0) {
            header(pageCount: pages.count)
            BinderPageCurl(pageCount: pages.count, spread: $spread) { index in
                BinderBookPage(
                    pockets: pages[index],
                    number: index + 1,
                    isLeft: index.isMultiple(of: BinderPages.Constants.pagesPerSpread),
                    lighting: sleeveLighting
                ) {
                    openCard = OpenCard(id: $0)
                }
            }
            .overlay {
                LinearGradient(
                    colors: [.clear, .black.opacity(Constants.spineOpacity), .clear],
                    startPoint: .leading,
                    endPoint: .trailing
                )
                .frame(width: Constants.spineWidth)
                .allowsHitTesting(false)
            }
        }
        .background(.themeGroupedBackground)
        .statusBarHidden()
        .task(id: tracksSleeveTilt) {
            sleeveLighting.tilt = .zero
            if tracksSleeveTilt {
                await CardMotionTilt.track { sleeveLighting.tilt = $0 }
            }
        }
        .onChange(of: pages.count) { _, count in
            // Cards removed elsewhere can take the last spread away.
            spread = min(spread, count / BinderPages.Constants.pagesPerSpread - 1)
        }
        // Swiping through the cards turns the book under them to match.
        .onChange(of: returnCard.cardID) { _, cardID in
            guard let index = items.firstIndex(where: { $0.id == cardID }) else { return }
            spread = BinderPages.spread(ofCardAt: index)
        }
        .sheet(item: $openCard) { card in
            NavigationStack {
                RouteDestinationView(route: .card(id: card.id, siblings: items.map(\.id)))
                    .navigationDestination(for: Route.self) { RouteDestinationView(route: $0) }
                    .toolbar {
                        ToolbarItem(placement: .confirmationAction) {
                            Button(.commonDoneButton) { openCard = nil }
                        }
                    }
            }
            .environment(\.returnCard, returnCard)
            .routeZoomNamespace()
        }
    }

    private func header(pageCount: Int) -> some View {
        let left = spread * BinderPages.Constants.pagesPerSpread + 1
        return HStack(spacing: Constants.headerSpacing) {
            Button(.commonDoneButton, systemImage: Constants.closeSymbol) { dismiss() }
                .labelStyle(.iconOnly)
                .buttonStyle(.glass)
                .buttonBorderShape(.circle)
            Text(binder.name)
                .font(.display(.headline))
                .lineLimit(1)
            Spacer()
            Text(.binderBookPagesLabel(left, left + 1, pageCount))
                .font(.subheadline)
                .monospacedDigit()
                .foregroundStyle(.secondary)
        }
        .padding(Constants.headerPadding)
    }
}
#endif
