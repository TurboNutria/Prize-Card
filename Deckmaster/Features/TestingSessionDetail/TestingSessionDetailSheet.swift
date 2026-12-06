/// The sheets a testing session page opens, one at a time.
enum TestingSessionDetailSheet: String, Identifiable {
    case logMatch
    case edit
    case shareImage

    var id: String { rawValue }
}
