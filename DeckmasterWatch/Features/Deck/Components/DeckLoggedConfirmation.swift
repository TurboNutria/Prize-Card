import SwiftUI

/// Takes the buttons' place while Undo, up in the toolbar, can still stop
/// the match: nothing here can be tapped, so a late tap logs nothing.
struct DeckLoggedConfirmation: View {
    let logged: DeckViewModel.Logged

    var body: some View {
        VStack(spacing: 2) {
            Image(systemName: "checkmark.circle.fill")
                .font(.title2)
                .foregroundStyle(tint)
                .symbolEffect(.bounce, value: logged.matchID)
            Text(message)
                .font(.headline)
            if let gameScore = logged.gameScore {
                Text(.roundGamesLabel(gameScore.scoreText))
                    .font(.footnote)
                    .monospacedDigit()
            }
            Text(logged.record.recordText)
                .font(.footnote)
                .foregroundStyle(.secondary)
                .monospacedDigit()
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity, minHeight: 92)
        .accessibilityElement(children: .combine)
    }

    private var tint: Color {
        switch logged.result {
        case .win: .green
        case .loss: .red
        case .tie: .secondary
        }
    }

    private var message: LocalizedStringResource {
        switch logged.result {
        case .win: .deckLoggedWinLabel
        case .loss: .deckLoggedLossLabel
        case .tie: .deckLoggedTieLabel
        }
    }
}
