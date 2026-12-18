#if DEBUG
import SwiftData
import SwiftUI

/// A small catalog and collection for previews and for launching with
/// `-DeckmasterSampleData YES`. Sets and counts are real; owned copies are not.
enum SampleData {
    static func makeDependencies() -> AppDependencies {
        // The sample catalog is made up: keep the launch check from refreshing it.
        UserDefaults.scratch.set(Date.now, forKey: CatalogUpdater.Constants.lastUpdatedKey)
        let dependencies = AppDependencies(modelContainer: try! StoreFactory.makeContainer(at: .inMemory), defaults: .scratch)
        seed(dependencies.modelContainer.mainContext)
        return dependencies
    }

    static func seed(_ context: ModelContext) {
        let series = CatalogSeries(seriesID: "me", name: "Mega Evolution")
        context.insert(series)

        let sets: [(id: String, code: String, name: String, official: Int, total: Int, owned: Int)] = [
            ("me06", "DLR", "Delta Reign", 103, 141, 58),
            ("me05", "PBL", "Pitch Black", 84, 120, 22),
            ("me03", "POR", "Perfect Order", 88, 124, 89),
        ]
        for (index, sample) in sets.enumerated() {
            let set = CatalogSet(setID: sample.id, name: sample.name)
            set.ptcglCode = sample.code
            set.officialCardCount = sample.official
            set.totalCardCount = sample.total
            set.isIndexed = true
            set.series = series
            context.insert(set)

            for number in 1...sample.owned {
                let cardID = "\(sample.id)-\(String(format: "%03d", number))"
                let owned = OwnedCard(cardID: cardID, variant: .normal, quantity: 1)
                owned.setID = sample.id
                owned.addedAt = .now.addingTimeInterval(Double(-index * 86_400 - number))
                context.insert(owned)
            }
        }

        // Give the sample deck searchable printings and a card to add.
        let printings: [(String, String, String, CardCategory)] = [
            ("me06", "001", "Zekrom", .pokemon),
            ("me05", "010", "Iono", .trainer),
            ("me03", "020", "Arven", .trainer),
            ("me06", "011", "Ultra Ball", .trainer),
        ]
        for (setID, number, name, category) in printings {
            let card = CatalogCard(cardID: "\(setID)-\(number)", setID: setID, localID: number, name: name, sortIndex: Int(number) ?? 0)
            card.categoryRaw = category.rawValue
            card.detailsFetchedAt = .now
            context.insert(card)
        }

        let profile = TrainerProfile(name: "Aura")
        profile.playerID = "2847193"
        context.insert(profile)
        try? context.save()
        seedDeck(context)
        seedBinders(context)
    }

    /// One binder with a full cover and one with two cards, for the cover layouts.
    private static func seedBinders(_ context: ModelContext) {
        let binders = SwiftDataBinderRepository(context: context)
        let card = { (number: Int) in
            CollectibleCard(cardID: "me06-\(String(format: "%03d", number))", setID: "me06", name: "Card \(number)", functionalKey: nil)
        }
        if let favourites = try? binders.createBinder(name: "Favourites") {
            try? binders.add((1...9).map(card), toBinder: favourites)
        }
        if let pair = try? binders.createBinder(name: "Pair") {
            try? binders.add([card(10), card(11)], toBinder: pair)
        }
    }

    /// A deck on its second version, after a casual match on the first, so
    /// stats and testing have versions to compare. Matches against two
    /// archetypes give matchup advice something to read.
    private static func seedDeck(_ context: ModelContext) {
        let decks = SwiftDataDeckRepository(context: context)
        let play = SwiftDataPlayRepository(context: context)
        let list = [
            DeckEntry(cardID: "me06-001", name: "Zekrom", count: 4, category: .pokemon),
            DeckEntry(cardID: "me05-010", name: "Iono", count: 4, category: .trainer),
        ]
        guard let deckID = try? decks.createDeck(name: "Zekrom", format: .standard, cards: list) else { return }
        _ = try? play.logMatch(MatchDraft(date: .now.addingTimeInterval(-86_400), result: .win, deckID: deckID))
        // Basic Energy has no art on TCGdex, so it shows the drawn token.
        _ = try? decks.saveList(list + [
            DeckEntry(cardID: "me03-020", name: "Arven", count: 2, category: .trainer),
            DeckEntry(cardID: "mee-004", name: "Basic Lightning Energy", count: 8, category: .energy),
        ], deckID: deckID)

        let opponents: [(id: String, name: String, results: [MatchResult])] = [
            ("gardevoir-ex", "Gardevoir", [.loss, .win, .loss, .loss, .loss, .loss]),
            ("charizard-ex", "Charizard", [.win, .win, .loss, .win, .win]),
        ]
        for (offset, opponent) in opponents.enumerated() {
            for (index, result) in opponent.results.enumerated() {
                let wentFirst = index.isMultiple(of: 2)
                _ = try? play.logMatch(MatchDraft(
                    date: .now.addingTimeInterval(Double(-(offset * 10 + index + 2) * 3_600)),
                    result: result,
                    games: [GameRecord(result, wentFirst: wentFirst)],
                    opponentArchetypeID: opponent.id,
                    opponentArchetypeName: opponent.name,
                    deckID: deckID
                ))
            }
        }
        seedEvents(play, deckID: deckID)
        seedPastEvents(play, deckID: deckID)
        try? SwiftDataProfileRepository(context: context).saveSignatureDeck(id: deckID)
    }

    /// Two finished events further back, so the trainer page and passport
    /// show stamps of different kinds.
    private static func seedPastEvents(_ play: SwiftDataPlayRepository, deckID: UUID) {
        let day: TimeInterval = 86_400
        let events: [(String, TournamentCategory, TournamentVenue?, TimeInterval, [MatchResult], Int, Int)] = [
            ("Barcelona Regional", .regional, TournamentVenue(name: "Fira", city: "Barcelona", latitude: 41.3743, longitude: 2.1493), 60, [.win, .win, .loss, .win, .tie, .win, .loss], 48, 812),
            ("Online Challenge", .online, nil, 35, [.win, .win, .loss], 3, 16),
        ]
        for (name, category, venue, daysAgo, results, placing, players) in events {
            let date = Date.now.addingTimeInterval(-daysAgo * day)
            guard let id = try? play.createTournament(TournamentDraft(name: name, date: date, category: category, venue: venue, deckID: deckID)) else { continue }
            for (index, result) in results.enumerated() {
                _ = try? play.logMatch(MatchDraft(
                    date: date.addingTimeInterval(Double(index) * 3_600),
                    result: result,
                    games: [GameRecord(result, wentFirst: index.isMultiple(of: 2))],
                    opponentArchetypeName: index.isMultiple(of: 2) ? "Gardevoir" : "Charizard",
                    deckID: deckID,
                    tournamentID: id,
                    round: index + 1
                ))
            }
            try? play.finishTournament(tournamentID: id, placing: placing, playerCount: players)
        }
    }

    /// A finished League Cup last month with a venue for the map, a League
    /// Challenge in progress and a testing session in progress, so Play shows
    /// every kind of row.
    private static func seedEvents(_ play: SwiftDataPlayRepository, deckID: UUID) {
        let day: TimeInterval = 86_400
        let cupDate = Date.now.addingTimeInterval(-20 * day)
        let venue = TournamentVenue(name: "Card Hub", city: "Madrid", latitude: 40.4168, longitude: -3.7038)
        if let cupID = try? play.createTournament(TournamentDraft(name: "League Cup", date: cupDate, category: .leagueCup, venue: venue, deckID: deckID)) {
            let rounds: [(MatchResult, [MatchResult], String)] = [
                (.win, [.win, .loss, .win], "Gardevoir"),
                (.win, [.win, .win], "Dragapult"),
                (.loss, [.loss, .win, .loss], "Charizard"),
                (.win, [.win, .win], "Raging Bolt"),
            ]
            for (index, round) in rounds.enumerated() {
                _ = try? play.logMatch(MatchDraft(
                    date: cupDate.addingTimeInterval(Double(index) * 3_600),
                    result: round.0,
                    games: round.1.enumerated().map { GameRecord($1, wentFirst: $0.isMultiple(of: 2)) },
                    opponentArchetypeName: round.2,
                    deckID: deckID,
                    tournamentID: cupID,
                    round: index + 1
                ))
            }
            try? play.finishTournament(tournamentID: cupID, placing: 5, playerCount: 42)
        }
        if let challengeID = try? play.createTournament(TournamentDraft(name: "League Challenge", date: .now, category: .leagueChallenge, deckID: deckID)) {
            for (index, result) in [MatchResult.win, .loss].enumerated() {
                _ = try? play.logMatch(MatchDraft(
                    date: .now.addingTimeInterval(Double(index - 2) * 1_800),
                    result: result,
                    games: [GameRecord(result, wentFirst: index.isMultiple(of: 2))],
                    opponentArchetypeName: "Gholdengo",
                    deckID: deckID,
                    tournamentID: challengeID,
                    round: index + 1
                ))
            }
        }
        if let sessionID = try? play.createTestingSession(TestingSessionDraft(name: "Mirror practice", date: .now, deckID: deckID)) {
            for result in [MatchResult.win, .win, .loss] {
                _ = try? play.logMatch(MatchDraft(date: .now, result: result, opponentArchetypeName: "Zekrom", deckID: deckID, testingSessionID: sessionID))
            }
            // A game pasted from Live, for the game log page.
            let logID = UUID()
            var live = MatchDraft(
                date: .now,
                result: .win,
                games: [GameRecord(.win, wentFirst: false, logID: logID)],
                opponentArchetypeName: "Alakazam",
                deckID: deckID,
                testingSessionID: sessionID
            )
            live.newLogs = [logID: SampleLiveLog.text]
            _ = try? play.logMatch(live)
        }
    }
}

struct SampleDataPreview: PreviewModifier {
    static func makeSharedContext() -> AppDependencies {
        SampleData.makeDependencies()
    }

    func body(content: Content, context: AppDependencies) -> some View {
        content
            .modelContainer(context.modelContainer)
            .dependencies(context)
            .environment(NavigationModel())
    }
}

extension PreviewTrait where T == Preview.ViewTraits {
    static var sampleData: Self { .modifier(SampleDataPreview()) }
}
#endif
