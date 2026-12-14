/// Sheets that menu commands open from anywhere in the app, over the
/// whole window instead of over one page.
enum AppSheet: Identifiable {
    case newDeck
    /// A PTCGL list from the clipboard, straight to the import review.
    case newDeckFromList(String)
    /// Straight to the page where a list is pasted.
    case pasteDeck
    case logMatch
    case newTournament
    case newTestingSession
    case backup

    var id: String {
        switch self {
        case .newDeck: "newDeck"
        case .newDeckFromList: "newDeckFromList"
        case .pasteDeck: "pasteDeck"
        case .logMatch: "logMatch"
        case .newTournament: "newTournament"
        case .newTestingSession: "newTestingSession"
        case .backup: "backup"
        }
    }
}
