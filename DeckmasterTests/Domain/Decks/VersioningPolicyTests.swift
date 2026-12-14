import Testing
@testable import Deckmaster

struct VersioningPolicyTests {
    private let current: [DeckEntry] = [.pokemon("Dreepy", 4), .trainer("Iono", 4, id: "pal-185")]

    @Test func savingTheSameListChangesNothing() {
        let reordered = Array(current.reversed())
        #expect(VersioningPolicy.action(saving: reordered, over: current, currentNumber: 1, currentMatchCount: 3) == .nothingChanged)
    }

    @Test func anUnplayedVersionIsEditedInPlace() {
        let edited = current + [.trainer("Arven", 1)]
        #expect(VersioningPolicy.action(saving: edited, over: current, currentNumber: 1, currentMatchCount: 0) == .updateCurrentVersion)
    }

    @Test func aSuggestionStartsANewVersionOnlyWhenItChangesTheList() {
        let edited = current + [.trainer("Arven", 1)]
        for matches in [0, 3] {
            #expect(VersioningPolicy.action(saving: edited, over: current, currentNumber: 1, currentMatchCount: matches, isSuggestion: true) == .createVersion(number: 2))
            #expect(VersioningPolicy.action(saving: current, over: current, currentNumber: 1, currentMatchCount: matches, isSuggestion: true) == .nothingChanged)
        }
    }

    @Test func aPlayedVersionKeepsItsListAndANewOneStarts() {
        let edited = current + [.trainer("Arven", 1)]
        #expect(VersioningPolicy.action(saving: edited, over: current, currentNumber: 2, currentMatchCount: 5) == .createVersion(number: 3))
    }

    @Test func swappingPrintingsOfAPlayedListEditsItInPlace() {
        let swapped: [DeckEntry] = [.pokemon("Dreepy", 4), .trainer("Iono", 4, id: "paf-80")]
        #expect(VersioningPolicy.action(saving: swapped, over: current, currentNumber: 1, currentMatchCount: 5) == .updateCurrentVersion)
    }
}
