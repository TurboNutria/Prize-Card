import SwiftData
import SwiftUI

/// Pick active decks, then one proxy sheet for all of them.
struct ProxyDeckPickerView: View {
    /// Active decks, in the Decks grid's order.
    @Query(Self.activeDecks) private var decks: [Deck]
    @State private var viewModel = ProxyDeckPickerViewModel()
    /// Kept from the tap on Next: the stack rebuilds the pushed sheet often,
    /// and fresh values every time would redraw it without end.
    @State private var proxyDecks: [Deck] = []
    @State private var isShowingProxies = false
    @Environment(\.dismiss) private var dismiss

    private static var activeDecks: FetchDescriptor<Deck> {
        let predicate = #Predicate<Deck> { $0.isArchived == false }
        let sort = [SortDescriptor(\Deck.lastPlayedAt, order: .reverse), SortDescriptor(\Deck.updatedAt, order: .reverse)]
        return FetchDescriptor(predicate: predicate, sortBy: sort)
    }

    var body: some View {
        let chosenIDs = viewModel.chosen(in: decks.map(\.uuid))
        NavigationStack {
            List(decks) { deck in
                ProxyDeckRow(name: deck.name, cardCount: deck.cardCount, isSelected: viewModel.selected.contains(deck.uuid)) {
                    viewModel.toggle(deck.uuid)
                }
                .themedRowBackground()
            }
            .themedGroupedList()
            .navigationTitle(.proxyDeckPickerTitle)
            .inlineNavigationTitle()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(.commonCancelButton) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(.proxyDeckPickerNextButton) {
                        let chosen = Set(chosenIDs)
                        proxyDecks = decks.filter { chosen.contains($0.uuid) }
                        isShowingProxies = true
                    }
                    .disabled(chosenIDs.isEmpty)
                }
            }
            .navigationDestination(isPresented: $isShowingProxies) {
                MultiDeckProxySheet(decks: proxyDecks)
            }
        }
        .environment(\.closeProxySheet, dismiss)
        .sheetFrame()
    }
}
