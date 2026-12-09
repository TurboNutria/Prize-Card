import Foundation

/// One tournament as the trainer page and the passport stamp it: what it
/// was, where, and how it went.
nonisolated struct TournamentStamp: Hashable, Sendable, Identifiable {
    let id: UUID
    let name: String
    let date: Date
    let category: TournamentCategory
    /// Nil online and when no place was noted.
    let city: String?
    let placing: Int?
    let playerCount: Int?
    let record: WinLossRecord
    let isFinished: Bool

    init(
        id: UUID = UUID(),
        name: String,
        date: Date,
        category: TournamentCategory,
        city: String? = nil,
        placing: Int? = nil,
        playerCount: Int? = nil,
        record: WinLossRecord = WinLossRecord(),
        isFinished: Bool = true
    ) {
        self.id = id
        self.name = name
        self.date = date
        self.category = category
        self.city = city
        self.placing = placing
        self.playerCount = playerCount
        self.record = record
        self.isFinished = isFinished
    }
}
