import SwiftUI

/// The app's corner radii. A shape inside another rounded shape takes the
/// outer radius minus the padding between them, so the curves stay parallel.
nonisolated enum CornerRadius {
    /// Headers, hero cells, maps and previews.
    static let container: CGFloat = 24
    /// Grouped rows.
    static let section: CGFloat = 16
    /// Tiles in grids, such as sets.
    static let tile: CGFloat = 12
    /// Shapes inside a section's rows: the container less the rows' 16pt padding.
    static let inset: CGFloat = 8
}

extension Shape where Self == RoundedRectangle {
    static var containerRect: RoundedRectangle {
        RoundedRectangle(cornerRadius: CornerRadius.container, style: .continuous)
    }

    static var tileRect: RoundedRectangle {
        RoundedRectangle(cornerRadius: CornerRadius.tile, style: .continuous)
    }

    static var insetRect: RoundedRectangle {
        RoundedRectangle(cornerRadius: CornerRadius.inset, style: .continuous)
    }
}
