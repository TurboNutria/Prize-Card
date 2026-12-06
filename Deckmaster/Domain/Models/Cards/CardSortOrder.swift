/// How a binder or deck orders its cards on screen.
nonisolated enum CardSortOrder: String, CaseIterable, Identifiable, Sendable {
    /// The binder's own order, or the deck list's.
    case custom
    case name
    case set

    var id: String { rawValue }
}
