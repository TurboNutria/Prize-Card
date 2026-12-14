import Foundation
import SwiftData

/// Backups of the UserData store. Records are matched by their synced ids:
/// decks, matches, tournaments and testing sessions by `uuid`, archetypes
/// by id, owned cards by card and variant, binders by `uuid`, and versions
/// by deck and number.
final class SwiftDataBackupRepository: BackupRepository {
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    // MARK: Export

    func export(at date: Date) throws -> BackupFile {
        let profile = try context.fetch(FetchDescriptor<TrainerProfile>(sortBy: [SortDescriptor(\.createdAt)])).first
        return BackupFile(
            exportedAt: date,
            profile: profile.map {
                BackupProfile(
                    name: $0.name, avatarCardID: $0.avatarCardID, avatarPhoto: $0.avatarPhoto, createdAt: $0.createdAt,
                    playerID: $0.playerID, signatureDeckID: $0.signatureDeckID
                )
            },
            ownedCards: try context.fetch(FetchDescriptor<OwnedCard>(sortBy: [SortDescriptor(\.cardID)])).map {
                BackupOwnedCard(
                    cardID: $0.cardID, variant: $0.variantRaw, quantity: $0.quantity, isFeatured: $0.isFeatured,
                    setID: $0.setID, name: $0.name, functionalKey: $0.functionalKey, addedAt: $0.addedAt
                )
            },
            customArchetypes: try context.fetch(FetchDescriptor<CustomArchetype>(sortBy: [SortDescriptor(\.createdAt)])).map {
                BackupCustomArchetype(archetypeID: $0.archetypeID, name: $0.name, iconCardID: $0.iconCardID, createdAt: $0.createdAt)
            },
            decks: try context.fetch(FetchDescriptor<Deck>(sortBy: [SortDescriptor(\.createdAt)])).map(backupDeck),
            tournaments: try context.fetch(FetchDescriptor<Tournament>(sortBy: [SortDescriptor(\.date)])).map { tournament in
                BackupTournament(
                    uuid: tournament.uuid, name: tournament.name, date: tournament.date, category: tournament.categoryRaw,
                    venueName: tournament.venueName, city: tournament.city, latitude: tournament.latitude, longitude: tournament.longitude,
                    playerCount: tournament.playerCount, placing: tournament.placing, notes: tournament.notes,
                    isFinished: tournament.isFinished, createdAt: tournament.createdAt,
                    deckID: tournament.deckID, deckName: tournament.deckName, version: reference(to: tournament.version)
                )
            },
            testingSessions: try context.fetch(FetchDescriptor<TestingSession>(sortBy: [SortDescriptor(\.date)])).map {
                BackupTestingSession(
                    uuid: $0.uuid, name: $0.name, date: $0.date, notes: $0.notes, isFinished: $0.isFinished,
                    createdAt: $0.createdAt, deckID: $0.deckID, deckName: $0.deckName
                )
            },
            matches: try context.fetch(FetchDescriptor<Match>(sortBy: [SortDescriptor(\.date)])).map { match in
                BackupMatch(
                    uuid: match.uuid, date: match.date, result: match.resultRaw, games: match.games,
                    opponentArchetypeID: match.opponentArchetypeID, opponentArchetypeName: match.opponentArchetypeName,
                    notes: match.notes, createdAt: match.createdAt, deckID: match.deckID, deckName: match.deckName,
                    version: reference(to: match.version), tournamentID: match.tournament?.uuid, round: match.round,
                    testingSessionID: match.testingSession?.uuid
                )
            },
            binders: try context.fetch(FetchDescriptor<Binder>(sortBy: [SortDescriptor(\.sortOrder)])).map { binder in
                BackupBinder(
                    uuid: binder.uuid, name: binder.name, coverCardIDs: binder.coverCardIDs, sortOrder: binder.sortOrder,
                    createdAt: binder.createdAt, updatedAt: binder.updatedAt,
                    cards: binder.orderedCards.map {
                        BackupBinderCard(cardID: $0.cardID, name: $0.name, setID: $0.setID, position: $0.position, addedAt: $0.addedAt)
                    }
                )
            },
            gameLogs: try context.fetch(FetchDescriptor<GameLog>(sortBy: [SortDescriptor(\.createdAt)])).map {
                BackupGameLog(uuid: $0.uuid, matchID: $0.matchID, text: $0.text, createdAt: $0.createdAt)
            }
        )
    }

    private func backupDeck(_ deck: Deck) -> BackupDeck {
        BackupDeck(
            uuid: deck.uuid, name: deck.name, format: deck.formatRaw, archetypeID: deck.archetypeID,
            heroCardID: deck.heroCardID, backgroundCardID: deck.backgroundCardID, createdAt: deck.createdAt,
            updatedAt: deck.updatedAt, lastPlayedAt: deck.lastPlayedAt, isArchived: deck.isArchived,
            isFavorite: deck.isFavorite,
            versions: (deck.versions ?? []).sorted { $0.number < $1.number }.map { version in
                BackupDeckVersion(number: version.number, createdAt: version.createdAt, cards: version.sortedCards.map {
                    BackupDeckCard(
                        cardID: $0.cardID, name: $0.name, functionalKey: $0.functionalKey,
                        section: $0.sectionRaw, count: $0.count, position: $0.position
                    )
                })
            }
        )
    }

    private func reference(to version: DeckVersion?) -> BackupVersionReference? {
        guard let version, let deckID = version.deck?.uuid else { return nil }
        return BackupVersionReference(deckID: deckID, number: version.number)
    }

    // MARK: Import

    func summary(of file: BackupFile) throws -> BackupImportSummary {
        try merge(file, applying: false)
    }

    func importBackup(_ file: BackupFile) throws -> BackupImportSummary {
        let summary = try merge(file, applying: true)
        try context.save()
        return summary
    }

    /// One pass for both: counting what's new, and with `applying`, inserting it.
    private func merge(_ file: BackupFile, applying: Bool) throws -> BackupImportSummary {
        var summary = BackupImportSummary()

        if let profile = file.profile, try context.fetchCount(FetchDescriptor<TrainerProfile>()) == 0 {
            summary.addsProfile = true
            if applying {
                let new = TrainerProfile(name: profile.name)
                new.avatarCardID = profile.avatarCardID
                new.avatarPhoto = profile.avatarPhoto
                new.createdAt = profile.createdAt
                new.playerID = profile.playerID
                new.signatureDeckID = profile.signatureDeckID
                context.insert(new)
            }
        }

        let owned = Dictionary(
            try context.fetch(FetchDescriptor<OwnedCard>()).map { ("\($0.cardID)|\($0.variantRaw)", $0) },
            uniquingKeysWith: { first, second in first.quantity >= second.quantity ? first : second }
        )
        for card in file.ownedCards where card.quantity > 0 {
            if let existing = owned["\(card.cardID)|\(card.variant)"] {
                guard card.quantity > existing.quantity || (card.isFeatured && !existing.isFeatured) else { continue }
                if card.quantity > existing.quantity { summary.ownedCardsRaised += 1 }
                if applying {
                    existing.quantity = max(existing.quantity, card.quantity)
                    existing.isFeatured = existing.isFeatured || card.isFeatured
                }
            } else {
                summary.ownedCardsAdded += 1
                if applying { context.insert(ownedCard(from: card)) }
            }
        }

        let archetypeIDs = Set(try context.fetch(FetchDescriptor<CustomArchetype>()).map(\.archetypeID))
        for archetype in file.customArchetypes where !archetypeIDs.contains(archetype.archetypeID) {
            summary.customArchetypes += 1
            if applying {
                let new = CustomArchetype(name: archetype.name)
                new.archetypeID = archetype.archetypeID
                new.iconCardID = archetype.iconCardID
                new.createdAt = archetype.createdAt
                context.insert(new)
            }
        }

        let binderIDs = Set(try context.fetch(FetchDescriptor<Binder>()).map(\.uuid))
        for binder in file.binders ?? [] where !binderIDs.contains(binder.uuid) {
            summary.binders += 1
            if applying { insert(binder) }
        }

        let decks = try context.fetch(FetchDescriptor<Deck>())
        let deckIDs = Set(decks.map(\.uuid))
        var versions: [BackupVersionReference: DeckVersion] = [:]
        for deck in decks {
            for version in deck.versions ?? [] {
                versions[BackupVersionReference(deckID: deck.uuid, number: version.number)] = version
            }
        }
        for deck in file.decks where !deckIDs.contains(deck.uuid) {
            summary.decks += 1
            if applying {
                for (number, version) in insert(deck) {
                    versions[BackupVersionReference(deckID: deck.uuid, number: number)] = version
                }
            }
        }

        var tournaments = Dictionary(
            try context.fetch(FetchDescriptor<Tournament>()).map { ($0.uuid, $0) },
            uniquingKeysWith: { first, _ in first }
        )
        for tournament in file.tournaments where tournaments[tournament.uuid] == nil {
            summary.tournaments += 1
            if applying {
                let new = self.tournament(from: tournament)
                new.version = tournament.version.flatMap { versions[$0] }
                context.insert(new)
                tournaments[tournament.uuid] = new
            }
        }

        var sessions = Dictionary(
            try context.fetch(FetchDescriptor<TestingSession>()).map { ($0.uuid, $0) },
            uniquingKeysWith: { first, _ in first }
        )
        for session in file.testingSessions where sessions[session.uuid] == nil {
            summary.testingSessions += 1
            if applying {
                let new = TestingSession(name: session.name, date: session.date)
                new.uuid = session.uuid
                new.notes = session.notes
                new.isFinished = session.isFinished
                new.createdAt = session.createdAt
                new.deckID = session.deckID
                new.deckName = session.deckName
                context.insert(new)
                sessions[session.uuid] = new
            }
        }

        let matchIDs = Set(try context.fetch(FetchDescriptor<Match>()).map(\.uuid))
        for match in file.matches where !matchIDs.contains(match.uuid) {
            summary.matches += 1
            if applying {
                let new = self.match(from: match)
                context.insert(new)
                new.version = match.version.flatMap { versions[$0] }
                new.tournament = match.tournamentID.flatMap { tournaments[$0] }
                new.testingSession = match.testingSessionID.flatMap { sessions[$0] }
            }
        }

        // Part of their match, so they aren't counted apart.
        if applying {
            let logIDs = Set(try context.fetch(FetchDescriptor<GameLog>()).map(\.uuid))
            let knownMatches = matchIDs.union(file.matches.map(\.uuid))
            for log in file.gameLogs ?? [] where !logIDs.contains(log.uuid) && knownMatches.contains(log.matchID) {
                let new = GameLog(uuid: log.uuid, matchID: log.matchID, text: log.text)
                new.createdAt = log.createdAt
                context.insert(new)
            }
        }
        return summary
    }

    private func ownedCard(from card: BackupOwnedCard) -> OwnedCard {
        let new = OwnedCard(cardID: card.cardID, variant: .normal, quantity: card.quantity)
        new.variantRaw = card.variant
        new.isFeatured = card.isFeatured
        new.setID = card.setID
        new.name = card.name
        new.functionalKey = card.functionalKey
        new.addedAt = card.addedAt
        return new
    }

    private func insert(_ binder: BackupBinder) {
        let new = Binder(name: binder.name, sortOrder: binder.sortOrder)
        new.uuid = binder.uuid
        new.coverCardIDs = binder.coverCardIDs
        new.createdAt = binder.createdAt
        new.updatedAt = binder.updatedAt
        context.insert(new)
        for card in binder.cards {
            let slot = BinderCard(cardID: card.cardID, name: card.name, setID: card.setID, position: card.position)
            slot.addedAt = card.addedAt
            context.insert(slot)
            slot.binder = new
        }
    }

    /// Returns the deck's versions by number, for matches and tournaments to link to.
    private func insert(_ deck: BackupDeck) -> [Int: DeckVersion] {
        let new = Deck(name: deck.name, format: .standard)
        new.uuid = deck.uuid
        new.formatRaw = deck.format
        new.archetypeID = deck.archetypeID
        new.heroCardID = deck.heroCardID
        new.backgroundCardID = deck.backgroundCardID
        new.createdAt = deck.createdAt
        new.updatedAt = deck.updatedAt
        new.lastPlayedAt = deck.lastPlayedAt
        new.isArchived = deck.isArchived
        new.isFavorite = deck.isFavorite ?? false
        context.insert(new)
        var versions: [Int: DeckVersion] = [:]
        for version in deck.versions {
            let newVersion = DeckVersion(number: version.number)
            newVersion.createdAt = version.createdAt
            context.insert(newVersion)
            newVersion.deck = new
            for card in version.cards {
                let newCard = DeckCard(cardID: card.cardID, name: card.name, count: card.count, position: card.position)
                newCard.functionalKey = card.functionalKey
                newCard.sectionRaw = card.section
                context.insert(newCard)
                newCard.version = newVersion
            }
            versions[version.number] = newVersion
        }
        return versions
    }

    private func tournament(from tournament: BackupTournament) -> Tournament {
        let new = Tournament(name: tournament.name, date: tournament.date, category: .leagueChallenge)
        new.uuid = tournament.uuid
        new.categoryRaw = tournament.category
        new.venueName = tournament.venueName
        new.city = tournament.city
        new.latitude = tournament.latitude
        new.longitude = tournament.longitude
        new.playerCount = tournament.playerCount
        new.placing = tournament.placing
        new.notes = tournament.notes
        new.isFinished = tournament.isFinished
        new.createdAt = tournament.createdAt
        new.deckID = tournament.deckID
        new.deckName = tournament.deckName
        return new
    }

    private func match(from match: BackupMatch) -> Match {
        let new = Match(date: match.date, result: .win)
        new.uuid = match.uuid
        new.resultRaw = match.result
        new.games = match.games
        new.opponentArchetypeID = match.opponentArchetypeID
        new.opponentArchetypeName = match.opponentArchetypeName
        new.notes = match.notes
        new.createdAt = match.createdAt
        new.deckID = match.deckID
        new.deckName = match.deckName
        new.round = match.round
        return new
    }
}
