import SwiftUI

/// Places the trainer header's avatar, name, details and button, in that
/// order: stacked and centred, or in one row with the button at the end.
/// The pieces are the same views either way, so a change of axis in an
/// animation moves them instead of swapping a stack for a row.
struct TrainerHeaderLayout: Layout {
    var axis: Axis
    var spacing: CGFloat
    var rowSpacing: CGFloat
    var buttonTopPadding: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.replacingUnspecifiedDimensions().width
        let height = frames(width: width, subviews: subviews).map(\.maxY).max() ?? .zero
        return CGSize(width: width, height: height)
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
        switch axis {
        case .vertical: stackFrames(width: width, subviews: subviews)
        case .horizontal: rowFrames(width: width, subviews: subviews)
        }
    }

    /// Each piece centred under the one before; the button a little lower.
    private func stackFrames(width: CGFloat, subviews: Subviews) -> [CGRect] {
        var y: CGFloat = .zero
        return subviews.indices.map { index in
            let size = subviews[index].sizeThatFits(ProposedViewSize(width: width, height: nil))
            if index != subviews.startIndex {
                y += spacing + (index == subviews.endIndex - 1 ? buttonTopPadding : .zero)
            }
            let frame = CGRect(x: (width - size.width) / 2, y: y, width: size.width, height: size.height)
            y = frame.maxY
            return frame
        }
    }

    /// The avatar first, the button last, and the texts stacked between them.
    private func rowFrames(width: CGFloat, subviews: Subviews) -> [CGRect] {
        guard subviews.count == 4 else { return stackFrames(width: width, subviews: subviews) }
        let avatar = subviews[0].sizeThatFits(.unspecified)
        let button = subviews[3].sizeThatFits(.unspecified)
        let textX = avatar.width + rowSpacing
        let textWidth = max(width - textX - button.width - rowSpacing, .zero)
        let name = subviews[1].sizeThatFits(ProposedViewSize(width: textWidth, height: nil))
        let details = subviews[2].sizeThatFits(ProposedViewSize(width: textWidth, height: nil))
        let textHeight = name.height + spacing + details.height
        let height = max(avatar.height, textHeight, button.height)
        let textY = (height - textHeight) / 2
        return [
            CGRect(x: .zero, y: (height - avatar.height) / 2, width: avatar.width, height: avatar.height),
            CGRect(x: textX, y: textY, width: min(name.width, textWidth), height: name.height),
            CGRect(x: textX, y: textY + name.height + spacing, width: min(details.width, textWidth), height: details.height),
            CGRect(x: width - button.width, y: (height - button.height) / 2, width: button.width, height: button.height),
        ]
    }
}
