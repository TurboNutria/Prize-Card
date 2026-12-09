import SwiftUI

extension TournamentCategory {
    /// Each kind of event inks its stamp in its own colour, the same in every theme.
    var stampColor: Color {
        switch self {
        case .leagueChallenge: .red
        case .leagueCup: .blue
        case .regional: .purple
        case .international: .orange
        case .worlds: .yellow
        case .online: .green
        }
    }

    /// League events get a square stamp, bigger events a round one.
    var hasSquareStamp: Bool {
        switch self {
        case .leagueChallenge, .online: true
        case .leagueCup, .regional, .international, .worlds: false
        }
    }
}
