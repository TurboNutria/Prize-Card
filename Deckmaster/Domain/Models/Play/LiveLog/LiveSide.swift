/// Which player a line of a Live log is about, from the trainer's side.
nonisolated enum LiveSide: Hashable, Sendable {
    case you
    case opponent

    var other: LiveSide {
        self == .you ? .opponent : .you
    }
}
