import SwiftUI

/// Two columns filling the space offered: the leading one takes a share of
/// the width, up to a maximum, and the trailing one the rest. Both get the
/// full height. A fraction of 1 leaves the trailing column no room; the
/// share animates, so a column can open and close.
struct TwoColumnLayout: Layout {
    var leadingFraction: CGFloat
    var maxLeadingWidth: CGFloat = .infinity
    /// Holds the leading column's shape on a page narrowing past its share.
    var minLeadingWidth: CGFloat = .zero
    var spacing: CGFloat

    var animatableData: CGFloat {
        get { leadingFraction }
        set { leadingFraction = newValue }
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        proposal.replacingUnspecifiedDimensions()
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let leadingWidth = max(min((bounds.width - spacing) * leadingFraction, maxLeadingWidth), minLeadingWidth)
        let trailingWidth = max(bounds.width - spacing - leadingWidth, .zero)
        var x = bounds.minX
        for (index, subview) in subviews.enumerated() {
            let width = index == subviews.startIndex ? leadingWidth : trailingWidth
            subview.place(at: CGPoint(x: x, y: bounds.minY), proposal: ProposedViewSize(width: width, height: bounds.height))
            x += width + spacing
        }
    }
}
