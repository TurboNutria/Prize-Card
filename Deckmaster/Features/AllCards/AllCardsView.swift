import SwiftData
import SwiftUI

/// Every card in the collection, by set or by name.
struct AllCardsView: View {
    @State private var viewModel: AllCardsViewModel
    @Query(filter: #Predicate<OwnedCard> { $0.quantity > 0 }) private var owned: [OwnedCard]

    init(viewModel: AllCardsViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        AllCardsContentView(owned: owned, viewModel: viewModel)
    }
}
