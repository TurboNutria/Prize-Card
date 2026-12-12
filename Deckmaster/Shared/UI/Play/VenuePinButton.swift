import SwiftUI

/// A tournament's pin on a map: a trophy in the theme's colour.
struct VenuePinButton: View {
    private enum Constants {
        static let symbol = "trophy.fill"
        static let padding: CGFloat = 8
    }

    let name: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: Constants.symbol)
                .font(.caption)
                .foregroundStyle(.themeOnAccent)
                .padding(Constants.padding)
                .background(.themeFill, in: .circle)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(name))
    }
}
