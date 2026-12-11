import SwiftUI

/// The result as a letter on a tile tinted in its colour: "W" on green.
struct MatchResultBadge: View {
    private enum Constants {
        static let cornerFraction: CGFloat = 0.28
        static let fontFraction: CGFloat = 0.5
    }

    let result: MatchResult

    var body: some View {
        GeometryReader { proxy in
            let side = min(proxy.size.width, proxy.size.height)
            DimensionalSurface(
                color: result.tint,
                shape: RoundedRectangle(cornerRadius: side * Constants.cornerFraction, style: .continuous),
                prominence: .tinted
            )
            .overlay {
                Text(result.letter)
                    .font(.system(size: side * Constants.fontFraction, weight: .bold, design: .rounded))
                    .foregroundStyle(result.tint.litGradient)
            }
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityElement()
        .accessibilityLabel(Text(result.title))
    }
}
