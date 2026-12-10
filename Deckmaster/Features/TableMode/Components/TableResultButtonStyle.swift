import SwiftUI

/// A solid block in the result's colour that fills whatever room it gets.
struct TableResultButtonStyle: ButtonStyle {
    enum Constants {
        static let cornerRadius: CGFloat = 22
        /// Dark text clears 4.5:1 on the system green, red and grey alike.
        static let labelOpacity = 0.85
        static let pressedOpacity = 0.7
        static let pressedScale = 0.97
        /// Long words like "Empate" shrink to fit the narrow Tie button.
        static let minimumScale = 0.5
        static let labelPadding: CGFloat = 8
    }

    let tint: Color
    let isLarge: Bool

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.display(isLarge ? .largeTitle : .title2))
            .textCase(.uppercase)
            .lineLimit(1)
            .minimumScaleFactor(Constants.minimumScale)
            .padding(.horizontal, Constants.labelPadding)
            .foregroundStyle(.black.opacity(Constants.labelOpacity))
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(tint, in: .rect(cornerRadius: Constants.cornerRadius))
            .opacity(configuration.isPressed ? Constants.pressedOpacity : 1)
            .scaleEffect(configuration.isPressed ? Constants.pressedScale : 1)
            .contentShape(.rect(cornerRadius: Constants.cornerRadius))
    }
}
