import SwiftData
import SwiftUI

/// Every printing that plays as the card, newest first: the one in the deck
/// is marked, and choosing another swaps it in with the same copies.
struct PrintingPickerView: View {
    private enum Constants {
        static let notFoundSymbol = "rectangle.portrait.slash"
    }

    let onPick: (PickedCard) -> Void

    @State private var viewModel: PrintingPickerViewModel
    @Query private var cards: [CatalogCard]
    @Environment(\.dismiss) private var dismiss

    init(cardID: String, viewModel: PrintingPickerViewModel, onPick: @escaping (PickedCard) -> Void) {
        self.onPick = onPick
        _viewModel = State(initialValue: viewModel)
        _cards = Query(filter: #Predicate<CatalogCard> { $0.cardID == cardID })
    }

    var body: some View {
        NavigationStack {
            Group {
                if let card = cards.first {
                    PrintingPickerContentView(card: card, viewModel: viewModel) { picked in
                        onPick(picked)
                        dismiss()
                    }
                } else {
                    ContentUnavailableView { EmptyStateLabel(.cardDetailNotFoundLabel, symbol: Constants.notFoundSymbol, tone: .neutral) }
                }
            }
            .background(.themeGroupedBackground)
            .navigationTitle(.printingPickerTitle)
            .inlineNavigationTitle()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(.commonCancelButton) { dismiss() }
                }
            }
        }
        .sheetFrame()
    }
}
