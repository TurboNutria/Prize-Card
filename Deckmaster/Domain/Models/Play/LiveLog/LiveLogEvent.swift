/// One line of a Live log, with the "- " lines under it and the "•" list
/// that ends either.
nonisolated struct LiveLogEvent: Hashable, Sendable {
    /// Nil when the line names no player, like "Lucky Helmet was activated."
    var side: LiveSide?
    var action: LiveLogAction
    /// The "•" list: card names, or the lines of a damage breakdown.
    var items: [String] = []
    /// Only top-level lines have details.
    var details: [LiveLogEvent] = []

    /// The "•" list when it holds cards.
    var revealedCards: [String] {
        action.listsCards ? items : []
    }
}
