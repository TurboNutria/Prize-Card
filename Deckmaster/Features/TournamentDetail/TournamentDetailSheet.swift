/// The sheets a tournament page opens, one at a time.
enum TournamentDetailSheet: String, Identifiable {
    case addRound
    case edit
    case finish
    case shareImage

    var id: String { rawValue }
}
