import SwiftUI

/// Two columns filling the space offered: the leading one takes a share of
/// the width, up to a maximum, and the trailing one the rest. Both get the
/// full height.
struct TwoColumnLayout: Layout {
    var leadingFraction: CGFloat
    var maxLeadingWidth: CGFloat = .infinity
    var spacing: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        proposal.replacingUnspecifiedDimensions()
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let leadingWidth = min((bounds.width - spacing) * leadingFraction, maxLeadingWidth)
        let trailingWidth = max(bounds.width - spacing - leadingWidth, .zero)
        var x = bounds.minX
        for (index, subview) in subviews.enumerated() {
            let width = index == subviews.startIndex ? leadingWidth : trailingWidth
            subview.place(at: CGPoint(x: x, y: bounds.minY), proposal: ProposedViewSize(width: width, height: bounds.height))
            x += width + spacing
        }
    }
}
