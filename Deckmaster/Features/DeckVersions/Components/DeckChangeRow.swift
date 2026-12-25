import SwiftUI

/// "Iono   2 → 4   +2".
struct DeckChangeRow: View {
    private enum Constants {
        static let spacing: CGFloat = 12
    }

    let change: DeckChange

    var body: some View {
        HStack(spacing: Constants.spacing) {
            Text(change.name)
            Spacer()
            if change.kind == .changed {
                Text(verbatim: "\(change.oldCount) → \(change.newCount)")
                    .foregroundStyle(.themeSecondaryText)
            }
            Text(change.delta, format: .number.sign(strategy: .always()))
                .fontWeight(.semibold)
                .foregroundStyle(change.delta > 0 ? .green : .red)
        }
        .monospacedDigit()
        .accessibilityElement(children: .combine)
    }
}
