import SwiftUI

/// Adds a game from a log copied in Pokémon TCG Live. The system Paste
/// button reads the clipboard without asking for permission each time.
struct LiveGamePasteRow: View {
    let onPaste: (String) -> Void

    var body: some View {
        HStack {
            VStack(alignment: .leading) {
                Text(.logMatchLivePasteLabel)
                Text(.logMatchLivePasteHint)
                    .font(.footnote)
                    .foregroundStyle(.themeSecondaryText)
            }
            Spacer()
            PasteButton(payloadType: String.self) { strings in
                onPaste(strings.joined(separator: "\n"))
            }
            .buttonBorderShape(.capsule)
        }
    }
}
