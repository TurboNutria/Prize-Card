import SwiftUI

/// The opponent's archetype, opening the picker.
struct TableOpponentButton: View {
    private enum Constants {
        static let height: CGFloat = 56
        static let chevron = "chevron.right"
    }

    let name: String?
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                VStack(alignment: .leading) {
                    Text(.tableModeOpponentLabel)
                        .font(.caption)
                        .foregroundStyle(.themeSecondaryText)
                    Group {
                        if let name {
                            Text(name)
                        } else {
                            Text(.logMatchNoOpponentOption)
                        }
                    }
                    .font(.headline)
                    .lineLimit(1)
                }
                Spacer(minLength: 0)
                Image(systemName: Constants.chevron)
                    .foregroundStyle(.themeSecondaryText)
            }
            .padding(.horizontal)
            .frame(maxWidth: .infinity, minHeight: Constants.height)
            .contentShape(.rect)
        }
        .buttonStyle(.glass)
    }
}
