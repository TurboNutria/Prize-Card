import SwiftUI

/// Faint rings from the top corner, like the fine print behind a passport page.
struct PassportPatternView: View {
    private enum Constants {
        static let spacing: CGFloat = 7
        static let lineWidth: CGFloat = 0.75
        static let opacity = 0.06
        /// The rings' centre, as a share of the size.
        static let centre = UnitPoint(x: 0.85, y: 0.2)
    }

    var body: some View {
        Canvas { context, size in
            let centre = CGPoint(x: size.width * Constants.centre.x, y: size.height * Constants.centre.y)
            let reach = hypot(max(centre.x, size.width - centre.x), max(centre.y, size.height - centre.y))
            var radius = Constants.spacing
            var rings = Path()
            while radius < reach {
                rings.addEllipse(in: CGRect(x: centre.x - radius, y: centre.y - radius, width: radius * 2, height: radius * 2))
                radius += Constants.spacing
            }
            context.stroke(rings, with: .foreground, lineWidth: Constants.lineWidth)
        }
        .opacity(Constants.opacity)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
