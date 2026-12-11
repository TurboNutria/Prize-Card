import SwiftUI

/// Which column a section takes when `SectionColumnsLayout` splits.
nonisolated enum SectionColumn {
    case leading, trailing
}

private nonisolated struct SectionColumnKey: LayoutValueKey {
    static let defaultValue = SectionColumn.leading
}

extension View {
    /// The column this section moves to when its page has room for two.
    func sectionColumn(_ column: SectionColumn) -> some View {
        layoutValue(key: SectionColumnKey.self, value: column)
    }
}

/// A page's sections in one column, or split into two equal columns side by
/// side, each keeping its order. The sections are the same views either way,
/// so a change of `isSplit` in an animation moves them into place, glass and
/// all, instead of swapping one layout for another.
struct SectionColumnsLayout: Layout {
    var isSplit: Bool
    var spacing: CGFloat
    var columnSpacing: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.replacingUnspecifiedDimensions().width
        let height = frames(width: width, subviews: subviews).map(\.maxY).max() ?? .zero
        return CGSize(width: width, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        for (subview, frame) in zip(subviews, frames(width: bounds.width, subviews: subviews)) {
            subview.place(
                at: CGPoint(x: bounds.minX + frame.minX, y: bounds.minY + frame.minY),
                proposal: ProposedViewSize(width: frame.width, height: frame.height)
            )
        }
    }

    private func frames(width: CGFloat, subviews: Subviews) -> [CGRect] {
        let columnWidth = isSplit ? max((width - columnSpacing) / 2, .zero) : width
        var leadingBottom: CGFloat?
        var trailingBottom: CGFloat?
        return subviews.map { subview in
            let isTrailing = isSplit && subview[SectionColumnKey.self] == .trailing
            let size = subview.sizeThatFits(ProposedViewSize(width: columnWidth, height: nil))
            let bottom = isTrailing ? trailingBottom : leadingBottom
            let y = bottom.map { $0 + spacing } ?? .zero
            let frame = CGRect(x: isTrailing ? columnWidth + columnSpacing : .zero, y: y, width: columnWidth, height: size.height)
            if isTrailing { trailingBottom = frame.maxY } else { leadingBottom = frame.maxY }
            return frame
        }
    }
}
