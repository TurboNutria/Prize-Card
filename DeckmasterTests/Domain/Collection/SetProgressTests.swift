import Foundation
import Testing
@testable import Deckmaster

struct SetProgressTests {
    @Test func countsDistinctMainSetCardsAcrossVariants() throws {
        let owned = [
            entry("me06-011", "me06", "011", at: 1),
            entry("me06-011", "me06", "011", at: 2),
            entry("me06-001", "me06", "001", at: 3),
            entry("me06-112", "me06", "112", at: 4),
        ]
        let progress = try #require(SetProgress.compute(owned: owned, officialCounts: ["me06": 103])["me06"])

        #expect(progress.ownedCards == 2)
        #expect(progress.officialCards == 103)
        #expect(progress.lastAdded == date(4))
    }

    @Test(arguments: [
        ("001", 103, true),
        ("103", 103, true),
        ("104", 103, false),
        ("SWSH001", 307, true),
        ("TG01", 30, true),
        ("FOUR", 100, false),
        ("000", 100, false),
    ])
    func mainSetMembership(number: String, official: Int, expected: Bool) {
        #expect(SetProgress.isInMainSet(number: number, officialCount: official) == expected)
    }

    @Test func owningOnlySecretRaresIsZeroPercent() throws {
        let progress = try #require(SetProgress.compute(owned: [entry("me06-130", "me06", "130", at: 1)], officialCounts: ["me06": 103])["me06"])
        #expect(progress.fraction == 0)
        #expect(!progress.isComplete)
    }

    @Test func owningEveryOfficialCardIsComplete() throws {
        let owned = [
            entry("tst-1", "tst", "1", at: 1),
            entry("tst-2", "tst", "2", at: 2),
            entry("tst-3", "tst", "3", at: 3),
        ]
        let progress = try #require(SetProgress.compute(owned: owned, officialCounts: ["tst": 3])["tst"])
        #expect(progress.isComplete)
    }

    @Test func missingOneOfficialCardIsNotComplete() throws {
        let owned = [entry("tst-1", "tst", "1", at: 1), entry("tst-2", "tst", "2", at: 2), entry("tst-4", "tst", "4", at: 3)]
        let progress = try #require(SetProgress.compute(owned: owned, officialCounts: ["tst": 3])["tst"])
        #expect(!progress.isComplete)
    }

    @Test func setWithoutOfficialCountIsNeverComplete() throws {
        let progress = try #require(SetProgress.compute(owned: [entry("tst-1", "tst", "1", at: 1)], officialCounts: ["tst": 0])["tst"])
        #expect(!progress.isComplete)
    }

    private func entry(_ cardID: String, _ setID: String, _ number: String, at days: Double) -> SetProgress.Entry {
        SetProgress.Entry(cardID: cardID, setID: setID, number: number, addedAt: date(days))
    }

    private func date(_ days: Double) -> Date {
        Date(timeIntervalSince1970: days * 86_400)
    }
}
