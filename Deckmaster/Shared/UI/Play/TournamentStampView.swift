import SwiftUI

/// A tournament as an ink stamp: its kind, place, date and result inside a
/// double ring in the kind's colour, tilted a little as if pressed by hand.
/// The trainer page and the passport share it; `side` sets its size.
struct TournamentStampView: View {
    private enum Constants {
        static let borderFraction: CGFloat = 0.035
        static let innerInsetFraction: CGFloat = 0.07
        static let innerBorderFraction: CGFloat = 0.015
        static let squareCornerFraction: CGFloat = 0.18
        static let titleFraction: CGFloat = 0.17
        static let detailFraction: CGFloat = 0.12
        static let resultFraction: CGFloat = 0.15
        static let contentPaddingFraction: CGFloat = 0.14
        static let lineSpacingFraction: CGFloat = 0.02
        static let dash: [CGFloat] = [2, 2]
        static let maximumTilt = 10.0
        static let inkOpacity = 0.9
        static let minimumScale: CGFloat = 0.6
    }

    let stamp: TournamentStamp
    let side: CGFloat
    var passportFoilPhase: Float?

    var body: some View {
        let color = stamp.category.stampColor
        ZStack {
            outline
                .strokeBorder(color, lineWidth: side * Constants.borderFraction)
            if let passportFoilPhase {
                outline.strokeBorder(
                    ShaderLibrary.passportStampFoil(.boundingRect, .float(passportFoilPhase)),
                    lineWidth: side * Constants.borderFraction
                )
                .accessibilityHidden(true)
            }
            outline
                .strokeBorder(color, style: StrokeStyle(lineWidth: side * Constants.innerBorderFraction, dash: Constants.dash))
                .padding(side * Constants.innerInsetFraction)
            VStack(spacing: side * Constants.lineSpacingFraction) {
                Text(stamp.category.stampTitle)
                    .font(.system(size: side * Constants.titleFraction, weight: .heavy, design: .rounded))
                if let place = stamp.placeText {
                    Text(place)
                        .font(.system(size: side * Constants.detailFraction, weight: .semibold))
                }
                Text(stamp.date, format: .dateTime.day().month(.abbreviated))
                    .font(.system(size: side * Constants.detailFraction, weight: .semibold))
                    .textCase(.uppercase)
                if let result = stamp.resultText {
                    Text(result)
                        .font(.system(size: side * Constants.resultFraction, weight: .black, design: .rounded))
                        .monospacedDigit()
                }
            }
            .lineLimit(1)
            .minimumScaleFactor(Constants.minimumScale)
            .padding(side * Constants.contentPaddingFraction)
        }
        .foregroundStyle(color)
        .opacity(Constants.inkOpacity)
        .frame(width: side, height: side)
        .routeZoomAnchor(in: outline)
        .rotationEffect(.degrees(tilt))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(accessibilityText))
    }

    /// Half the side as corner radius draws a circle, so one shape serves both.
    private var outline: RoundedRectangle {
        let cornerRadius = stamp.category.hasSquareStamp ? side * Constants.squareCornerFraction : side / 2
        return RoundedRectangle(cornerRadius: cornerRadius, style: .circular)
    }

    /// From the tournament's id, so a stamp keeps its angle between renders and devices.
    private var tilt: Double {
        let byte = withUnsafeBytes(of: stamp.id.uuid) { $0[0] }
        return (Double(byte) / Double(UInt8.max) * 2 - 1) * Constants.maximumTilt
    }

    /// "League Challenge, Madrid, Nov 16, 1st of 32".
    private var accessibilityText: String {
        [
            String(localized: stamp.category.title),
            stamp.placeText,
            stamp.date.formatted(date: .abbreviated, time: .omitted),
            stamp.placingText,
        ]
        .compactMap(\.self)
        .joined(separator: ", ")
    }
}
