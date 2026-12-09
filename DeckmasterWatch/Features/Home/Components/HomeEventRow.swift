import SwiftUI

/// The event's deck with a trophy or a flask on it, then "Cup Madrid" over
/// "Round 4 · 2–1–0", or "Game 2 · 1–0" while a round is being played.
struct HomeEventRow: View {
    let event: WatchEvent
    let deck: WatchDeck?
    let thumbnailURL: URL?
    /// The tournament's round in progress on the watch.
    let round: RoundProgress?

    var body: some View {
        HStack(spacing: 8) {
            DeckThumbnailView(name: deck?.name ?? event.name, url: thumbnailURL)
                .overlay(alignment: .bottomTrailing) {
                    Image(systemName: event.kind == .tournament ? "trophy.fill" : "flask.fill")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundStyle(.white)
                        .padding(3)
                        .background(.tint, in: .circle)
                        .offset(x: 3, y: 3)
                }
            VStack(alignment: .leading) {
                Text(event.name)
                    .lineLimit(2)
                Text(detail)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
            }
        }
    }

    private var detail: LocalizedStringResource {
        switch event.kind {
        case .testing:
            return .homeTestingEventLabel(event.record.recordText)
        case .tournament:
            if let round, !round.games.isEmpty {
                return .homeRoundInProgressLabel(round.gameNumber, round.score.scoreText)
            }
            return .homeTournamentEventLabel(event.nextRound ?? 1, event.record.recordText)
        }
    }
}
