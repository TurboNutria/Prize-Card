import SwiftUI

/// Decks and alternate printings are short enough to lay out in full. This
/// keeps their height and every card's frame known while scrolling and resizing.
struct CardRowsLayout: Layout {
    let minimumWidth: CGFloat
    let columnSpacing: CGFloat
    let rowSpacing: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width.flatMap { $0.isFinite ? $0 : nil } ?? minimumWidth
        let frames = frames(width: width, subviews: subviews)
        return CGSize(width: width, height: frames.map(\.maxY).max() ?? .zero)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        for (subview, frame) in zip(subviews, frames(width: bounds.width, subviews: subviews)) {
            subview.place(
                at: CGPoint(x: bounds.minX + frame.minX, y: bounds.minY + frame.minY),
                proposal: ProposedViewSize(frame.size)
            )
        }
    }

    private func frames(width: CGFloat, subviews: Subviews) -> [CGRect] {
        let columns = max(1, Int((width + columnSpacing) / (minimumWidth + columnSpacing)))
        let cellWidth = (width + columnSpacing) / CGFloat(columns) - columnSpacing
        let proposal = ProposedViewSize(width: cellWidth, height: nil)
        var y: CGFloat = .zero
        var bottom: CGFloat = .zero
        return subviews.indices.map { index in
            let column = index % columns
            if column == 0, index > 0 { y = bottom + rowSpacing }
            let x = CGFloat(column) * (cellWidth + columnSpacing)
            let height = subviews[index].sizeThatFits(proposal).height
            bottom = max(bottom, y + height)
            return CGRect(x: x, y: y, width: cellWidth, height: height)
        }
    }
}
