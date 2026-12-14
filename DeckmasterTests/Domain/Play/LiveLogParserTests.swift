import Testing
@testable import Deckmaster

/// Real logs copied from Live (Dec 2026), with every username replaced.
struct LiveLogParserTests {
    private enum Names {
        static let all = ["PrizeTester_", "RivalLake", "Rivalworks", "RivalMyo"]
    }

    nonisolated static let fixtures = ["live-en-concede", "live-en-prizes", "live-es-win"]

    @Test func readsAConcededLoss() throws {
        let log = try LiveLogParser.parse(Fixture.text("live-en-concede"))

        #expect(log.language == .english)
        #expect(log.wentFirst == false)
        #expect(log.result == .loss)
        #expect(log.ending == LiveGameEnding(winner: .opponent, reason: .concede))
        #expect(log.turns.count == 6)
        #expect(log.turns.map(\.side) == [.opponent, .you, .opponent, .you, .opponent, .you])
        #expect(log.mulligans.isEmpty)
        #expect(log.prizeRace.last == LivePrizeCount(turn: 6, you: 6, opponent: 5))
        #expect(log.pokemonSeen(of: .opponent) == ["Mega Audino ex", "Latias ex", "Mega Rayquaza ex"])
        #expect(log.cardsSeen(of: .opponent).contains("Maximum Belt"))
    }

    @Test func readsALossOnPrizes() throws {
        let log = try LiveLogParser.parse(Fixture.text("live-en-prizes"))

        #expect(log.result == .loss)
        #expect(log.ending == LiveGameEnding(winner: .opponent, reason: .prizes))
        #expect(log.prizeRace.last?.you == 2)
        #expect(log.prizeRace.last?.opponent == 0)
        #expect(Set(log.pokemonSeen(of: .opponent)) == ["Dunsparce", "Abra", "Dudunsparce", "Kadabra", "Alakazam", "Fezandipiti ex", "Genesect"])
    }

    /// Live writes "Rivalworks put 24 damage counters on Rivalworks's Teal
    /// Mask Ogerpon ex", naming the wrong owner; the Knock Out line is right.
    @Test func trustsTheKnockOutOverLiveMislabellingTheOwner() throws {
        let log = try LiveLogParser.parse(Fixture.text("live-en-prizes"))

        let knockOuts = log.allEvents.compactMap { event -> LiveSide? in
            if case .knockedOut("Teal Mask Ogerpon ex") = event.action { return event.side }
            return nil
        }
        #expect(knockOuts == [.you])
        #expect(!log.cardsSeen(of: .opponent).contains("Teal Mask Ogerpon ex"))
    }

    @Test func readsTheCardsOfOneLine() throws {
        let log = try LiveLogParser.parse(Fixture.text("live-en-prizes"))
        let actions = log.allEvents.map(\.action)

        #expect(actions.contains(.evolved(from: "Dunsparce", to: "Dudunsparce")))
        #expect(actions.contains(.attached(card: "Lucky Helmet", to: "Dunsparce")))
        #expect(actions.contains(.attacked(pokemon: "Teal Mask Ogerpon ex", move: "Myriad Leaf Shower", target: "Abra", damage: 120)))
        #expect(actions.contains(.playedStadium(card: "Battle Cage")))
        #expect(actions.contains(.addedToHand(card: "Meowth ex")))
        #expect(actions.contains(.addedToHand(card: nil)))
    }

    @Test func readsASpanishWinByConcession() throws {
        let log = try LiveLogParser.parse(Fixture.text("live-es-win"))

        #expect(log.language == .spanish)
        #expect(log.wentFirst == false)
        #expect(log.result == .win)
        #expect(log.ending == LiveGameEnding(winner: .you, reason: .concede))
        #expect(log.mulligans == [.opponent: 3])
        #expect(log.prizeRace.last?.you == 2)
        #expect(log.prizeRace.last?.opponent == 2)
        #expect(log.pokemonSeen(of: .opponent) == ["Solrock", "Groudon", "Lunatone", "Riolu", "Mega-Lucario ex", "Meowth ex"])
        // Shown by the mulligans before it was ever played.
        #expect(log.cardsSeen(of: .opponent).contains("Ciberentusiasta Descifracódigos"))
        let actions = log.allEvents.map(\.action)
        #expect(actions.contains(.evolved(from: "Drilbur", to: "Mega-Excadrill ex")))
        #expect(actions.contains(.attached(card: "Energía Lucha Básica", to: "Solrock")))
        #expect(actions.contains(.attacked(pokemon: "Mega-Excadrill ex", move: "Perforación Total", target: "Mega-Lucario ex", damage: 330)))
        #expect(actions.contains(.addedToHand(card: nil)))
    }

    @Test(arguments: fixtures)
    func storesNoPlayerName(fixture: String) throws {
        let text = try Fixture.text(fixture)
        let stored = try LiveLogParser.anonymized(text)

        #expect(Names.all.allSatisfy { !stored.contains($0) })
        #expect(stored.contains(LiveLogParser.Token.you))
        #expect(try LiveLogParser.parse(stored) == LiveLogParser.parse(text))
    }

    @Test(arguments: fixtures)
    func keepsNoPlayerNameInUnknownLines(fixture: String) throws {
        let log = try LiveLogParser.parse(Fixture.text(fixture))

        for event in log.allEvents {
            guard case .other(let text) = event.action else { continue }
            #expect(Names.all.allSatisfy { !text.contains($0) }, "\(text)")
        }
    }

    @Test func theSampleGameReads() throws {
        let log = try LiveLogParser.parse(SampleLiveLog.text)
        #expect(log.result == .win)
        #expect(log.ending?.reason == .concede)
        #expect(log.wentFirst == false)
    }

    @Test func refusesTextThatIsNotALog() {
        #expect(throws: LiveLogError.unreadable) { try LiveLogParser.parse("4 Dreepy TWM 128") }
        #expect(throws: LiveLogError.unreadable) { try LiveLogParser.parse("") }
    }

    @Test func needsTheTrainersHand() throws {
        let text = try Fixture.text("live-en-concede")
            .replacing("   • Mega Kangaskhan ex, Boss's Orders, Teal Mask Ogerpon ex, Passimian, Basic Grass Energy, Prism Energy, Lillie's Pearl\n", with: "")
        // The turn's draw names its card only for the trainer.
        #expect(try LiveLogParser.parse(text).result == .loss)

        let hidden = text.replacing(#/(?m)^PrizeTester_ drew (?!a card|\d)[^\n]+\n/#, with: "")
        // A card searched out is named for either player, and isn't enough.
        #expect(hidden.contains("- RivalLake drew Basic Lightning Energy."))
        #expect(throws: LiveLogError.unknownTrainer) { try LiveLogParser.parse(hidden) }
    }

    @Test func leavesTheResultOpenWhenTheGameHadNotEnded() throws {
        let text = try Fixture.text("live-en-concede").replacing("You conceded. RivalLake wins.\n", with: "")
        let log = try LiveLogParser.parse(text)

        #expect(log.result == nil)
        #expect(log.wentFirst == false)
    }
}
