import CoreGraphics

/// How big the cards are in binder, deck and set grids. One setting for all of them.
nonisolated enum CardGridZoom: Int, CaseIterable {
    private enum Constants {
        static let smallestWidth: CGFloat = 64
        static let smallWidth: CGFloat = 80
        static let mediumWidth: CGFloat = 100
        static let largeWidth: CGFloat = 140
        static let largestWidth: CGFloat = 200
        /// Still fits the narrowest iPhone, whatever the text size.
        static let maxScaledWidth: CGFloat = 320
    }

    case smallest
    case small
    case medium
    case large
    case largest

    static let storageKey = "cardGrid.zoom"

    /// The narrowest a card gets, before Dynamic Type scales it.
    var cellWidth: CGFloat {
        switch self {
        case .smallest: Constants.smallestWidth
        case .small: Constants.smallWidth
        case .medium: Constants.mediumWidth
        case .large: Constants.largeWidth
        case .largest: Constants.largestWidth
        }
    }

    /// The grid's minimum column width with Dynamic Type's scale applied.
    func minimumWidth(scaledBy textScale: CGFloat) -> CGFloat {
        min(cellWidth * textScale, Constants.maxScaledWidth)
    }

    /// `steps` levels bigger (or smaller when negative), stopping at either end.
    func zoomed(by steps: Int) -> Self {
        let cases = Self.allCases
        return cases[min(max(rawValue + steps, cases.startIndex), cases.endIndex - 1)]
    }
}

extension CardGridZoom {
    /// Match the actual spacing of the presets. Halfway between two stops
    /// in either pinch direction is the same proportional change in size.
    func nearest(to magnification: CGFloat) -> Self {
        guard magnification.isFinite else { return self }
        let width = cellWidth * magnification
        for (lower, upper) in zip(Self.allCases, Self.allCases.dropFirst()) {
            if width < (lower.cellWidth * upper.cellWidth).squareRoot() { return lower }
        }
        return .largest
    }

    /// Follow the fingers one-to-one, with a little give beyond the end stops.
    func previewScale(for magnification: CGFloat) -> CGFloat {
        guard magnification.isFinite else { return 1 }
        let lower = Self.smallest.cellWidth / cellWidth
        let upper = Self.largest.cellWidth / cellWidth
        let clamped = min(max(magnification, lower), upper)
        let excess = magnification - clamped
        let limit = clamped * 0.1
        return clamped + limit * (excess / (abs(excess) + limit))
    }
}
