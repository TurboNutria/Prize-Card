import Foundation
import Testing
@testable import Deckmaster

/// These raw values are written to the database. Changing one orphans saved data.
struct PersistedRawValuesTests {
    @Test func cardCategory() {
        #expect(CardCategory.allCases.map(\.rawValue) == ["pokemon", "trainer", "energy"])
    }

    @Test func cardVariant() {
        #expect(CardVariant.allCases.map(\.rawValue) == ["normal", "holo", "reverse", "firstEdition", "promo"])
    }

    @Test func gameFormat() {
        #expect(GameFormat.allCases.map(\.rawValue) == ["standard", "expanded"])
    }

    @Test func matchResult() {
        #expect(MatchResult.allCases.map(\.rawValue) == ["win", "loss", "tie"])
    }

    @Test func tournamentCategory() {
        #expect(TournamentCategory.allCases.map(\.rawValue) == [
            "leagueChallenge", "leagueCup", "regional", "international", "worlds", "online",
        ])
    }

    /// Saved in user defaults rather than the database, with the same risk.
    @Test func appTheme() {
        #expect(AppTheme.allCases.map(\.rawValue) == [
            "classic", "pastelPink", "pastelBlue", "pokedex", "green",
        ])
    }

    /// Choices saved before Red and Blue were folded into Pokédex and Classic.
    @Test func foldedAppThemes() {
        #expect(AppTheme(rawValue: "red") == .pokedex)
        #expect(AppTheme(rawValue: "blue") == .classic)
        #expect(AppTheme(rawValue: "unknown") == nil)
    }

    @Test func gameRecordCoding() throws {
        let logID = UUID()
        let games = [GameRecord(.win, wentFirst: true, logID: logID), GameRecord(.tie)]
        let json = try JSONEncoder().encode(games)
        let object = try #require(try JSONSerialization.jsonObject(with: json) as? [[String: Any]])
        #expect(object[0]["result"] as? String == "win")
        #expect(object[0]["wentFirst"] as? Bool == true)
        #expect(object[0]["logID"] as? String == logID.uuidString)
        #expect(object[1]["wentFirst"] == nil)
        #expect(try JSONDecoder().decode([GameRecord].self, from: json) == games)
    }

    /// Games saved before Live logs, and sent by an older watch, have no `logID`.
    @Test func gameRecordWithoutALog() throws {
        let json = Data(#"[{"result":"loss","wentFirst":false}]"#.utf8)
        #expect(try JSONDecoder().decode([GameRecord].self, from: json) == [GameRecord(.loss, wentFirst: false)])
    }
}
