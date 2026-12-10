import Foundation

/// Keeps Table mode's unfinished rounds on this device, one per tournament.
/// They stay local: a round only syncs once it's saved as a match.
protocol TableRoundStoring {
    func round(tournamentID: UUID) -> TableRound?
    func save(_ round: TableRound)
    func discardRound(tournamentID: UUID)
}
