/// How much of a page's graphic shows, by what the page puts on it.
nonisolated enum BackdropMood {
    /// A title or a header over a few panels of glass.
    case lively
    /// Rows of cards, whose own art must stay in front.
    case grid
    /// Forms, lists and sheets: a glow behind the rows, no more.
    case quiet
    /// The graphic as it is, small enough to pick a theme by.
    case swatch

    /// Header depth in points, peak colour and the tint left behind the rows.
    /// The swatch shows the full light field within its own bounds.
    var profile: (depth: Float, peak: Float, tint: Float) {
        switch self {
        case .lively: (540, 0.92, 0.055)
        case .grid: (360, 0.78, 0.035)
        case .quiet: (320, 0.44, 0.025)
        case .swatch: (0, 1, 0.55)
        }
    }
}
