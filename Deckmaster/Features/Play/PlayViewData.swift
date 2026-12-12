import CoreLocation
import Foundation

/// What the Play root shows: tournaments and testing sessions in progress on
/// top, then everything else by month, newest first, and the venues for the
/// map. Tournament rounds and testing matches show inside their event, never
/// on their own.
struct PlayViewData {
    enum Item: Identifiable {
        case tournament(Tournament)
        case testingSession(TestingSession)
        case match(Match)

        var id: UUID {
            switch self {
            case .tournament(let tournament): tournament.uuid
            case .testingSession(let session): session.uuid
            case .match(let match): match.uuid
            }
        }

        var date: Date {
            switch self {
            case .tournament(let tournament): tournament.date
            case .testingSession(let session): session.date
            case .match(let match): match.date
            }
        }
    }

    struct Month: Identifiable {
        /// The first day of the month.
        let id: Date
        let items: [Item]
    }

    struct Venue: Identifiable {
        let id: UUID
        let name: String
        let coordinate: CLLocationCoordinate2D

        /// Nil when the tournament has no place noted.
        init?(tournament: Tournament) {
            guard let latitude = tournament.latitude, let longitude = tournament.longitude else { return nil }
            id = tournament.uuid
            name = tournament.name
            coordinate = CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
        }
    }

    let inProgress: [Tournament]
    let testingInProgress: [TestingSession]
    let months: [Month]
    /// Hidden when it's empty: only tournaments with a place are on the map.
    let venues: [Venue]
    /// Nothing logged at all, whatever the filter.
    let isEmpty: Bool

    init(
        tournaments: [Tournament],
        testingSessions: [TestingSession] = [],
        casualMatches: [Match],
        filter: PlayFilter,
        calendar: Calendar = .current
    ) {
        isEmpty = tournaments.isEmpty && testingSessions.isEmpty && casualMatches.isEmpty
        let shownTournaments = filter.showsTournaments ? tournaments : []
        let shownSessions = filter.showsTesting ? testingSessions : []
        inProgress = shownTournaments.filter { !$0.isFinished }.sorted { $0.date > $1.date }
        testingInProgress = shownSessions.filter { !$0.isFinished }.sorted { $0.date > $1.date }

        let casual = casualMatches.filter { $0.tournament == nil && $0.testingSession == nil }
        let items = shownTournaments.filter(\.isFinished).map(Item.tournament)
            + shownSessions.filter(\.isFinished).map(Item.testingSession)
            + (filter.showsCasual ? casual.map(Item.match) : [])
        let byMonth = Dictionary(grouping: items) { item in
            calendar.dateInterval(of: .month, for: item.date)?.start ?? item.date
        }
        months = byMonth
            .map { Month(id: $0.key, items: $0.value.sorted { $0.date > $1.date }) }
            .sorted { $0.id > $1.id }

        venues = shownTournaments.compactMap(Venue.init(tournament:))
    }
}

extension PlayViewData.Item {
    var logTitle: String {
        switch self {
        case .tournament(let tournament): tournament.name
        case .testingSession(let session): session.name
        case .match(let match):
            if let opponent = match.opponentArchetypeName, !opponent.isEmpty {
                match.opponentTitle
            } else {
                match.deckName.isEmpty ? String(localized: match.result.title) : match.deckName
            }
        }
    }

    var logDetail: String {
        switch self {
        case .tournament(let tournament): tournament.dateAndDeckText
        case .testingSession(let session): session.dateAndDeckText
        case .match(let match):
            if let opponent = match.opponentArchetypeName, !opponent.isEmpty {
                match.dateAndDeckText
            } else {
                date.formatted(.dateTime.month(.abbreviated).day()) + TextSeparator.middleDot + String(localized: .playFilterCasualOption)
            }
        }
    }

    var logScore: String? {
        switch self {
        case .match(let match):
            match.games.isEmpty ? nil : WinLossRecord(match.games.map(\.result)).scoreText
        case .testingSession(let session):
            session.record.recordText
        case .tournament(let tournament):
            tournament.isFinished ? tournament.placingText ?? tournament.record.recordText : tournament.record.recordText
        }
    }
}
