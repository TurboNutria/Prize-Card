import SwiftUI

/// "Iono   4  − +". Stepping to zero takes the card out.
struct EditDeckListRow: View {
    let entry: DeckEntry
    let maxCopies: Int
    let onChange: (Int) -> Void

    var body: some View {
        Stepper(value: Binding(get: { entry.count }, set: { onChange($0) }), in: 0...maxCopies) {
            HStack {
                Text(entry.name)
                Spacer()
                Text(entry.count, format: .number)
                    .monospacedDigit()
                    .foregroundStyle(.themeSecondaryText)
                    .rollingNumber(entry.count)
            }
        }
    }
}
