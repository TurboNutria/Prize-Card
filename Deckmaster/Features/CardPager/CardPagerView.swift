import SwiftData
import SwiftUI

/// A card's page. Opened from a list, swiping sideways goes through the
/// list's cards, and going back returns to the one showing.
struct CardPagerView: View {
    @State private var viewModel: CardPagerViewModel
    private let onSwipe: (String) -> Void
    /// Read once here rather than by every page.
    @Query private var sets: [CatalogSet]
    @State private var hasAppeared = false
    @Environment(\.returnCard) private var returnCard

    init(viewModel: CardPagerViewModel, onSwipe: @escaping (String) -> Void) {
        self.onSwipe = onSwipe
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        Group {
            if viewModel.cardIDs.count > 1 {
                CardPagerScrollView(viewModel: viewModel, sets: sets)
            } else {
                CardDetailView(viewModel: viewModel.page(for: viewModel.currentID), sets: sets)
            }
        }
        .modifier(CardPagerToolbarModifier(viewModel: viewModel.page(for: viewModel.currentID)))
        .routeZoomDestination(.card(id: viewModel.currentID))
        .onAppear {
            // Back from a deck or binder opened here: swiping through its
            // cards may have moved the list under this page too.
            returnCard?.cardID = hasAppeared ? viewModel.currentID : nil
            hasAppeared = true
        }
        .onChange(of: viewModel.currentID) { _, cardID in
            returnCard?.cardID = cardID
            onSwipe(cardID)
        }
    }
}
