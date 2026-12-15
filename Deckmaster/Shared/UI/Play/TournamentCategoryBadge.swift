import SwiftUI

/// A tournament's kind as the small stamp Play's rows lead with: its short
/// title ("LC") in a dashed outline, or a trophy or globe where it won't fit.
struct TournamentCategoryBadge: View {
    private enum Constants {
        static let squareCornerFraction: CGFloat = 0.18
        static let roundCornerFraction: CGFloat = 0.5
        static let titleFraction: CGFloat = 0.30
        static let symbolFraction: CGFloat = 0.44
        static let padding: CGFloat = 4
        static let outerLineWidth: CGFloat = 1.5
        static let innerLineWidth: CGFloat = 0.75
        static let dash: [CGFloat] = [2, 2]
        static let innerInset: CGFloat = 3
        static let inkMix = 0.25
        static let tilt: Double = -7
    }

    let category: TournamentCategory
    let side: CGFloat

    var body: some View {
        let cornerFraction = category.hasSquareStamp ? Constants.squareCornerFraction : Constants.roundCornerFraction
        let outline = RoundedRectangle(cornerRadius: side * cornerFraction)
        ViewThatFits(in: .horizontal) {
            Text(category.stampTitle)
                .font(.system(size: side * Constants.titleFraction, weight: .heavy, design: .rounded))
                .fixedSize()
            Image(systemName: category == .online ? "globe" : "trophy")
                .font(.system(size: side * Constants.symbolFraction, weight: .semibold))
        }
        .padding(Constants.padding)
        .frame(width: side, height: side)
        .overlay(outline.strokeBorder(lineWidth: Constants.outerLineWidth))
        .overlay(outline.strokeBorder(style: StrokeStyle(lineWidth: Constants.innerLineWidth, dash: Constants.dash)).padding(Constants.innerInset))
        .foregroundStyle(category.stampColor.mix(with: .primary, by: Constants.inkMix))
        .rotationEffect(.degrees(Constants.tilt))
        .accessibilityLabel(Text(category.title))
    }
}
