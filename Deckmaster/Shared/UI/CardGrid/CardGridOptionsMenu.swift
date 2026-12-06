import SwiftUI

/// The card grid's toolbar menu: zoom in and out, and the sort order on
/// pages that have one.
struct CardGridOptionsMenu: View {
    private enum Constants {
        static let sortSymbol = "arrow.up.arrow.down"
        static let zoomSymbol = "plus.magnifyingglass"
        static let zoomInSymbol = "plus.magnifyingglass"
        static let zoomOutSymbol = "minus.magnifyingglass"
    }

    var sort: Binding<CardSortOrder>?
    /// What the page calls its own order: a binder's, or a deck list's.
    var customOrderTitle = LocalizedStringResource.cardGridCustomOrderOption
    /// The orders the page offers, in menu order.
    var sortOptions = CardSortOrder.allCases

    @AppStorage(CardGridZoom.storageKey) private var zoom = CardGridZoom.medium

    var body: some View {
        Menu(.cardGridOptionsButton, systemImage: sort == nil ? Constants.zoomSymbol : Constants.sortSymbol) {
            ControlGroup {
                Button(.cardGridZoomOutButton, systemImage: Constants.zoomOutSymbol) { step(-1) }
                    .disabled(zoom == CardGridZoom.allCases.first)
                Button(.cardGridZoomInButton, systemImage: Constants.zoomInSymbol) { step(1) }
                    .disabled(zoom == CardGridZoom.allCases.last)
            }
            .controlGroupStyle(.compactMenu)
            if let sort {
                Picker(.cardGridSortPicker, selection: sort) {
                    ForEach(sortOptions) { order in
                        Text(title(for: order)).tag(order)
                    }
                }
                .pickerStyle(.inline)
            }
        }
    }

    private func step(_ steps: Int) {
        withAnimation(.snappy) { zoom = zoom.zoomed(by: steps) }
    }

    private func title(for order: CardSortOrder) -> LocalizedStringResource {
        switch order {
        case .custom: customOrderTitle
        case .name: .cardGridNameOrderOption
        case .set: .cardGridSetOrderOption
        }
    }
}
