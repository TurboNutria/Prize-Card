import Foundation
import SwiftData

extension SchemaV9 {
    /// The Live log of one game, as copied from Live with both player names
    /// replaced. Kept apart from `Match`, so lists, stats and the watch
    /// never load it: a game's `GameRecord.logID` points here.
    @Model nonisolated final class GameLog {
        #Index<GameLog>([\.uuid], [\.matchID])

        var uuid: UUID = UUID()
        /// Not a relationship, so `Match` keeps its schema. Deleting a match
        /// deletes its logs in the repository.
        var matchID: UUID = UUID()
        var text: String = ""
        var createdAt: Date = Date.now

        init(uuid: UUID, matchID: UUID, text: String) {
            self.uuid = uuid
            self.matchID = matchID
            self.text = text
        }
    }
}
