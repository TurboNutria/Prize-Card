/// Decides when an edit starts a new version of a deck.
///
/// Stats are kept per version, so a list that has been played is never
/// rewritten. Accepting a suggestion also preserves an unplayed list.
/// Swapping printings of the same card plays the same, so it
/// updates the version in place even when it has matches.
nonisolated enum VersioningPolicy {
    static func action(
        saving new: [DeckEntry],
        over current: [DeckEntry],
        currentNumber: Int,
        currentMatchCount: Int,
        isSuggestion: Bool = false
    ) -> VersionSaveAction {
        guard printings(new) != printings(current) else { return .nothingChanged }
        if isSuggestion { return .createVersion(number: currentNumber + 1) }
        let playsDifferently = !DeckDiff.changes(from: current, to: new).isEmpty
        return playsDifferently && currentMatchCount > 0
            ? .createVersion(number: currentNumber + 1)
            : .updateCurrentVersion
    }

    static func printings(_ entries: [DeckEntry]) -> [String: Int] {
        entries.reduce(into: [:]) { $0[$1.cardID, default: 0] += $1.count }
    }
}
