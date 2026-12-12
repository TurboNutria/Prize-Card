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
            RoundedRectangle(cornerRadius: side * Constants.cornerFraction)
                .fill(result.tint.opacity(0.16))
                .overlay {
                    Text(result.letter)
                        .font(.system(size: side * Constants.fontFraction, weight: .bold, design: .monospaced))
                        .foregroundStyle(result.tint.mix(with: .primary, by: 0.45))
                }
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityElement()
        .accessibilityLabel(Text(result.title))
    }
}
