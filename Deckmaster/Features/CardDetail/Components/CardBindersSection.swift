import SwiftData
import SwiftUI

/// In binders: every binder holding this printing, each opening it, and a
/// menu to add the card to another one or to a new one. Cards not owned
/// can go in too, for a binder of wanted cards.
struct CardBindersSection: View {
    private enum Constants {
        static let addSymbol = "plus"
        static let newBinderSymbol = "folder.badge.plus"
    }

    let card: CatalogCard
    let theme: CardTheme
    let viewModel: CardDetailViewModel

    @Query private var slots: [BinderCard]
    @Query(sort: [SortDescriptor(\Binder.sortOrder), SortDescriptor(\Binder.createdAt)]) private var binders: [Binder]
    @State private var isCreating = false

    init(card: CatalogCard, theme: CardTheme, viewModel: CardDetailViewModel) {
        self.card = card
        self.theme = theme
        self.viewModel = viewModel
        let cardID = card.cardID
        _slots = Query(filter: #Predicate<BinderCard> { $0.cardID == cardID })
    }

    var body: some View {
        // A slot deleted with its binder can render once more before the query drops it.
        let holding = Set(slots.filter { !$0.isDeleted && $0.modelContext != nil }.compactMap { $0.binder?.uuid })
        let alive = binders.filter(\.isAlive)
        let inBinders = alive.filter { holding.contains($0.uuid) }
        let others = alive.filter { !holding.contains($0.uuid) }
        GlassSection(title: Text(.cardDetailInBindersLabel), titleStyle: theme.secondaryText) {
            if inBinders.isEmpty {
                Text(.cardDetailNoBindersValue)
                    .foregroundStyle(.themeSecondaryText)
            }
            ForEach(inBinders) { binder in
                GlassNavigationRow(value: .binder(id: binder.uuid)) {
                    Text(binder.name)
                }
            }
            Menu {
                ForEach(others) { binder in
                    Button(binder.name) { viewModel.addToBinder(binder.uuid, card: card.collectible) }
                }
                Section {
                    Button(.cardDetailNewBinderButton, systemImage: Constants.newBinderSymbol) { isCreating = true }
                }
            } label: {
                Label(.cardDetailAddToBinderButton, systemImage: Constants.addSymbol)
            }
        }
        .newBinderSheet(isPresented: $isCreating, cardID: card.cardID) { name in
            viewModel.addToNewBinder(named: name, card: card.collectible)
        }
    }
}
