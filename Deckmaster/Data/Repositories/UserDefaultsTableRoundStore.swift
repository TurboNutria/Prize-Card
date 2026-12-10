import Foundation

/// Table mode's unfinished rounds, as JSON in user defaults.
final class UserDefaultsTableRoundStore: TableRoundStoring {
    private enum Constants {
        static let key = "tableMode.rounds"
    }

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func round(tournamentID: UUID) -> TableRound? {
        rounds.first { $0.tournamentID == tournamentID }
    }

    func save(_ round: TableRound) {
        var rounds = rounds.filter { $0.tournamentID != round.tournamentID }
        rounds.append(round)
        write(rounds)
    }

    func discardRound(tournamentID: UUID) {
        write(rounds.filter { $0.tournamentID != tournamentID })
    }

    private var rounds: [TableRound] {
        defaults.data(forKey: Constants.key).flatMap { try? JSONDecoder().decode([TableRound].self, from: $0) } ?? []
    }

    private func write(_ rounds: [TableRound]) {
        defaults.set(try? JSONEncoder().encode(rounds), forKey: Constants.key)
    }
}
