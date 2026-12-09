import SwiftUI

/// "Win logged · 7–3–0" with Undo, while the match is still on the watch.
struct DeckLoggedBanner: View {
    let logged: DeckViewModel.Logged
    let onUndo: () -> Void

    var body: some View {
        VStack(spacing: 4) {
            Text(message)
                .font(.footnote)
                .monospacedDigit()
                .multilineTextAlignment(.center)
            Button(.deckUndoButton, action: onUndo)
                .buttonStyle(.bordered)
        }
        .padding(8)
        .frame(maxWidth: .infinity)
        .background(.background.secondary, in: .rect(cornerRadius: 16))
        .padding(.horizontal, 4)
        .sensoryFeedback(.success, trigger: logged.matchID)
    }

    private var message: LocalizedStringResource {
        switch logged.result {
        case .win: .deckLoggedWinLabel(logged.record.recordText)
        case .loss: .deckLoggedLossLabel(logged.record.recordText)
        case .tie: .deckLoggedTieLabel(logged.record.recordText)
        }
    }
}
