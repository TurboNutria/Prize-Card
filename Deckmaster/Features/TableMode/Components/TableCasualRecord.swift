import SwiftData
import SwiftUI

/// The deck's casual record today, with the results in order below it.
struct TableCasualRecord: View {
    private enum Constants {
        static let spacing: CGFloat = 6
        /// The latest results that fit on one line.
        static let shownResults = 10
        static let badgeSize: CGFloat = 24
    }

    @Query private var matches: [Match]

    init(deckID: UUID) {
        let startOfDay = Calendar.current.startOfDay(for: .now)
        _matches = Query(
            filter: #Predicate<Match> {
                $0.deckID == deckID && $0.tournament == nil && $0.testingSession == nil && $0.date >= startOfDay
            },
            sort: \Match.date
        )
    }

    var body: some View {
        VStack(spacing: Constants.spacing) {
            TableBigScore(text: WinLossRecord(matches.map(\.result)).scoreText)
            HStack(spacing: Constants.spacing) {
                ForEach(matches.suffix(Constants.shownResults)) { match in
                    MatchResultBadge(result: match.result)
                        .frame(width: Constants.badgeSize)
                }
            }
        }
    }
}
