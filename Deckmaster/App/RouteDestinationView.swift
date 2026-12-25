import SwiftUI

struct RouteDestinationView: View {
    let route: Route

    @Environment(\.dependencies) private var dependencies
    @Environment(NavigationModel.self) private var navigation: NavigationModel?

    var body: some View {
        Group {
            switch route {
            case .allCards:
                AllCardsView(viewModel: AllCardsViewModel(dependencies: dependencies))
            case .set(let id):
                SetDetailView(setID: id)
            case .card(let id, let siblings):
                CardPagerView(viewModel: CardPagerViewModel(
                    cardID: navigation?.swipedCard(on: route) ?? id,
                    siblings: siblings,
                    dependencies: dependencies
                )) {
                    navigation?.setSwipedCard($0, on: route)
                }
            case .binder(let id):
                BinderDetailView(viewModel: BinderDetailViewModel(binderID: id, dependencies: dependencies))
            case .deck(let id):
                DeckDetailView(viewModel: DeckDetailViewModel(deckID: id, dependencies: dependencies))
            case .deckVersions(let deckID):
                DeckVersionsView(deckID: deckID)
            case .deckVersionChanges(let deckID, let number):
                DeckVersionChangesView(deckID: deckID, number: number)
            case .deckStats(let deckID):
                DeckStatsView(deckID: deckID, viewModel: DeckStatsViewModel(dependencies: dependencies))
            case .match(let id):
                MatchDetailView(viewModel: MatchDetailViewModel(matchID: id, dependencies: dependencies))
            case .gameLog(let id):
                GameLogView(viewModel: GameLogViewModel(logID: id, dependencies: dependencies))
            case .tournament(let id):
                TournamentDetailView(viewModel: TournamentDetailViewModel(tournamentID: id, dependencies: dependencies))
            case .testingSession(let id):
                TestingSessionDetailView(viewModel: TestingSessionDetailViewModel(sessionID: id, dependencies: dependencies))
            case .venueMap:
                VenueMapView()
            }
        }
        .navigationBackground(.themeBackground)
    }
}
