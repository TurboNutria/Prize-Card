nonisolated enum LiveLogError: Error, Equatable {
    /// Not a game log copied from Live, or in a language it can't read yet.
    case unreadable
    /// The log never shows whose hand it was, so the sides can't be told apart.
    case unknownTrainer
}
