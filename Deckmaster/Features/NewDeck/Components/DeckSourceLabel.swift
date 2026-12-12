import SwiftUI

/// A small, single-ink drawing for each way to start a deck.
struct DeckSourceLabel: View {
    enum Source {
        case empty, paste, community

        var title: LocalizedStringResource {
            switch self {
            case .empty: .newDeckEmptyButton
            case .paste: .newDeckPasteLink
            case .community: .newDeckCommunityLink
            }
        }
    }

    let source: Source

    var body: some View {
        HStack(spacing: 16) {
            drawing
                .stroke(.themeHighlight, style: StrokeStyle(lineWidth: 1.5, lineCap: .round, lineJoin: .round))
                .frame(width: 48, height: 44)
                .accessibilityHidden(true)
            Text(source.title)
                .font(.body.weight(.medium))
                .fixedSize(horizontal: false, vertical: true)
                .alignmentGuide(.listRowSeparatorLeading) { $0[.leading] }
        }
        .padding(.vertical, 4)
    }

    private var drawing: Path {
        var path = Path()
        func line(_ points: (CGFloat, CGFloat)...) {
            path.addLines(points.map { CGPoint(x: $0.0, y: $0.1) })
        }
        func box(_ x: CGFloat, _ y: CGFloat, _ width: CGFloat, _ height: CGFloat) {
            path.addRoundedRect(in: CGRect(x: x, y: y, width: width, height: height),
                                cornerSize: CGSize(width: 2, height: 2))
        }

        switch source {
        case .empty:
            // An open deck box, with the add mark on its front.
            line((7, 18), (30, 22), (41, 16), (41, 35), (30, 41), (7, 37), (7, 18))
            line((7, 18), (2, 11), (25, 15), (30, 22), (30, 41))
            line((30, 22), (35, 14), (46, 8), (41, 16))
            line((7, 12), (18, 5), (41, 9), (41, 11))
            line((14, 28), (23, 30))
            line((18.5, 24.5), (18.5, 33.5))
        case .paste:
            // A card tucked behind a clipped list.
            line((15, 11), (5, 14), (11, 37), (15, 36))
            line((22, 7), (15, 7), (15, 40), (40, 40), (40, 7), (33, 7))
            box(22, 4, 11, 6)
            for y in [CGFloat(17), 24, 31] {
                line((20, y), (22, y))
                line((26, y), (35, y))
            }
        case .community:
            // Two overlapping trainer cards.
            line((22, 8), (20, 3), (2, 9), (11, 36), (20, 33))
            path.addEllipse(in: CGRect(x: 10, y: 11, width: 7, height: 7))
            line((12, 26), (11, 23), (14, 20), (20, 18))
            box(20, 8, 23, 32)
            path.addEllipse(in: CGRect(x: 27.5, y: 14, width: 8, height: 8))
            path.move(to: CGPoint(x: 24, y: 31))
            path.addCurve(to: CGPoint(x: 39, y: 31),
                          control1: CGPoint(x: 24, y: 23), control2: CGPoint(x: 39, y: 23))
            line((24, 31), (39, 31))
            line((27, 35), (36, 35))
        }
        return path
    }
}
