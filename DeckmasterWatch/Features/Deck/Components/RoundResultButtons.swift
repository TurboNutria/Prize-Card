import SwiftUI

/// Won and Lost for the game being played; below, ending the round when
/// time runs out, and throwing it away.
struct RoundResultButtons: View {
    private enum Constants {
        static let mainHeight: CGFloat = 40
    }

    let canDiscard: Bool
    let onGame: (MatchResult) -> Void
    let onTimeCalled: () -> Void
    let onDiscard: () -> Void
    @State private var isConfirmingDiscard = false

    var body: some View {
        VStack(spacing: 6) {
            HStack(spacing: 6) {
                game(.roundWonButton, .win, tint: .green)
                game(.roundLostButton, .loss, tint: .red)
            }
            .buttonStyle(.borderedProminent)
            Button(.roundTimeCalledButton, action: onTimeCalled)
                .buttonStyle(.bordered)
            if canDiscard {
                Button(.roundDiscardButton, role: .destructive) { isConfirmingDiscard = true }
                    .buttonStyle(.plain)
                    .font(.footnote)
                    .foregroundStyle(.red)
                    .padding(.vertical, 6)
            }
        }
        .confirmationDialog(Text(.roundDiscardConfirmTitle), isPresented: $isConfirmingDiscard, titleVisibility: .visible) {
            Button(.roundDiscardButton, role: .destructive, action: onDiscard)
        }
    }

    private func game(_ title: LocalizedStringResource, _ result: MatchResult, tint: Color) -> some View {
        Button { onGame(result) } label: {
            Text(title)
                .font(.headline)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .frame(maxWidth: .infinity, minHeight: Constants.mainHeight)
        }
        .tint(tint)
    }
}
