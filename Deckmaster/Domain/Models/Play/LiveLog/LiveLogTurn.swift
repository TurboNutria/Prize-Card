/// One turn of a Live game. Live doesn't number them; the parser counts.
nonisolated struct LiveLogTurn: Hashable, Sendable {
    var number: Int
    var side: LiveSide
    var events: [LiveLogEvent]
}
