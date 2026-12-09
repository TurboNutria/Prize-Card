import SwiftUI

/// The machine-readable lines on a strip at the foot, in a monospaced face.
struct PassportMachineLinesView: View {
    private enum Constants {
        static let horizontalPadding: CGFloat = 20
        static let verticalPadding: CGFloat = 14
        static let lineSpacing: CGFloat = 4
        static let fontSize: CGFloat = 15
        static let tracking: CGFloat = 1.5
        static let minimumScale: CGFloat = 0.5
        static let opacity = 0.85
    }

    let lines: [String]

    var body: some View {
        VStack(alignment: .leading, spacing: Constants.lineSpacing) {
            ForEach(Array(lines.enumerated()), id: \.offset) { _, line in
                Text(verbatim: line)
                    .font(.system(size: Constants.fontSize, weight: .medium, design: .monospaced))
                    .tracking(Constants.tracking)
                    .lineLimit(1)
                    .minimumScaleFactor(Constants.minimumScale)
            }
        }
        .opacity(Constants.opacity)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, Constants.horizontalPadding)
        .padding(.vertical, Constants.verticalPadding)
        .background(.themeSurface)
        .accessibilityHidden(true)
    }
}
