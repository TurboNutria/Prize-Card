import SwiftUI

/// Small single-ink illustrations for first use. Filters and errors keep their symbols.
struct FirstUseIllustration: View {
    enum Subject { case deckBox, playmat, binder, loupe }

    let subject: Subject

    init(_ subject: Subject) {
        self.subject = subject
    }

    var body: some View {
        drawing
            .stroke(.themeHighlight, style: StrokeStyle(lineWidth: 1.6, lineCap: .round, lineJoin: .round))
            .frame(width: 108, height: 100)
            .accessibilityHidden(true)
    }

    /// All drawings share a 108 × 100 point canvas.
    private var drawing: Path {
        var path = Path()
        func line(_ points: (CGFloat, CGFloat)...) {
            path.addLines(points.map { CGPoint(x: $0.0, y: $0.1) })
        }
        func box(_ x: CGFloat, _ y: CGFloat, _ width: CGFloat, _ height: CGFloat, radius: CGFloat = 2) {
            path.addRoundedRect(in: CGRect(x: x, y: y, width: width, height: height),
                                cornerSize: CGSize(width: radius, height: radius))
        }

        switch subject {
        case .deckBox:
            line((17, 44), (68, 52), (92, 40), (92, 81), (68, 94), (17, 86), (17, 44))
            line((17, 44), (5, 28), (56, 36), (68, 52), (68, 94))
            line((68, 52), (79, 34), (103, 22), (92, 40))
            line((25, 31), (25, 6), (76, 14), (76, 38))
            line((31, 32), (31, 13), (70, 19), (70, 46))
            line((34, 62), (51, 65), (51, 74), (34, 71), (34, 62))
            for x in stride(from: 76, through: 84, by: 4) {
                let start = CGFloat(x)
                line((start, 93 - start / 2), (start, 120 - start / 2))
            }
        case .playmat:
            // Rolled edge, centre fold and opposing active cards.
            line((16, 15), (102, 27), (91, 87), (5, 75), (16, 15))
            line((5, 75), (6, 79), (92, 91), (103, 31), (102, 27))
            line((11, 45), (96, 57))
            line((50, 25), (65, 27), (62, 46), (47, 44), (50, 25))
            line((46, 56), (61, 58), (58, 77), (43, 75), (46, 56))
            for i in 0..<3 {
                let x = 20 + CGFloat(i) * 9
                let y = 22 + CGFloat(i)
                line((x, y), (x + 6, y + 1), (x + 4, y + 11), (x - 2, y + 10), (x, y))
                let u = 88 - CGFloat(i) * 9
                let v = 80 - CGFloat(i)
                line((u, v), (u - 6, v - 1), (u - 4, v - 11), (u + 2, v - 10), (u, v))
            }
        case .binder:
            box(4, 17, 100, 68, radius: 5)
            box(8, 21, 40, 60)
            box(60, 21, 40, 60)
            for y in [CGFloat(31), 51, 71] {
                line((45, y), (51, y - 3), (57, y - 3), (63, y))
            }
            for x in [CGFloat(12), 29, 64, 81] {
                for y in [CGFloat(25), 53] {
                    box(x, y, 15, 24)
                    line((x + 3, y + 4), (x + 12, y + 4))
                }
            }
        case .loupe:
            path.move(to: CGPoint(x: 69, y: 49))
            path.addLine(to: CGPoint(x: 69, y: 14))
            path.addQuadCurve(to: CGPoint(x: 64, y: 9), control: CGPoint(x: 69, y: 9))
            path.addLine(to: CGPoint(x: 20, y: 9))
            path.addQuadCurve(to: CGPoint(x: 15, y: 14), control: CGPoint(x: 15, y: 9))
            path.addLine(to: CGPoint(x: 15, y: 80))
            path.addQuadCurve(to: CGPoint(x: 20, y: 85), control: CGPoint(x: 15, y: 85))
            path.addLine(to: CGPoint(x: 66, y: 85))
            box(21, 19, 42, 27)
            line((21, 14), (39, 14))
            line((22, 55), (46, 55))
            line((22, 61), (44, 61))
            line((22, 75), (34, 75))
            path.addEllipse(in: CGRect(x: 49, y: 49, width: 35, height: 35))
            line((78, 80), (93, 95), (97, 91), (82, 76))
            line((55, 62), (59, 57), (64, 55))
        }
        return path
    }
}
