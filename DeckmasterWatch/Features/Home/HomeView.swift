import SwiftUI

/// Testing sessions in progress, then the decks. Untitled, as watchOS lists
/// go: the space goes to the rows. Tournaments join in with their rounds.
struct HomeView: View {
    @Environment(WatchSession.self) private var session

    var body: some View {
        NavigationStack {
            content
                .navigationDestination(for: WatchRoute.self) { route in
                    switch route {
                    case .deck(let deckID, let destination):
                        DeckView(deckID: deckID, destination: destination, session: session)
                    }
                }
        }
        .task { await session.refresh() }
    }

    @ViewBuilder
    private var content: some View {
        if let snapshot = session.current {
            if snapshot.decks.isEmpty {
                HomeEmptyView(message: .homeNoDecksMessage)
            } else {
                list(snapshot)
            }
        } else {
            HomeEmptyView(message: .homeEmptyMessage)
        }
    }

    private func list(_ snapshot: WatchSnapshot) -> some View {
        List {
            let testing = snapshot.events.filter { $0.kind == .testing }
            if !testing.isEmpty {
                Section(.homeInProgressHeader) {
                    ForEach(testing) { event in
                        NavigationLink(value: WatchRoute.deck(event.deckID, destination: .testing(event.id))) {
                            HomeEventRow(event: event, deck: snapshot.deck(event.deckID), thumbnailURL: session.thumbnailURL(for: snapshot.deck(event.deckID)?.heroCardID))
                        }
                    }
                }
            }
            Section(.homeDecksHeader) {
                ForEach(snapshot.decks) { deck in
                    NavigationLink(value: WatchRoute.deck(deck.id, destination: nil)) {
                        HomeDeckRow(deck: deck, thumbnailURL: session.thumbnailURL(for: deck.heroCardID))
                    }
                }
            }
            if !session.outbox.entries.isEmpty {
                Section {
                    HomeUnsentRow(count: session.outbox.entries.count)
                }
            }
        }
        .refreshable { await session.refresh() }
    }
}
