import SwiftUI

/// A short capsule for the settings around a match (opponent, turn), so
/// they leave Win and Loss on the first screen. Taller than 32 pt, to stay easy to hit.
struct PillButtonStyle: ButtonStyle {
    private enum Constants {
        static let height: CGFloat = 34
        static let horizontalPadding: CGFloat = 10
        static let fillOpacity = 0.16
        static let selectedFillOpacity = 0.3
        static let pressedOpacity = 0.6
    }

    var isSelected = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.footnote.weight(.semibold))
            .foregroundStyle(isSelected ? AnyShapeStyle(.tint) : AnyShapeStyle(.primary))
            .padding(.horizontal, Constants.horizontalPadding)
            .frame(minHeight: Constants.height)
            .background(
                isSelected ? AnyShapeStyle(.tint.opacity(Constants.selectedFillOpacity)) : AnyShapeStyle(.white.opacity(Constants.fillOpacity)),
                in: .capsule
            )
            .contentShape(.capsule)
            .opacity(configuration.isPressed ? Constants.pressedOpacity : 1)
    }
}
