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
