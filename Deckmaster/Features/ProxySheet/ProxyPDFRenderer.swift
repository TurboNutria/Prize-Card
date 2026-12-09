import CoreGraphics
import CoreText
import Foundation

/// Draws the proxy pages: each card's art at real size, a small "Playtest"
/// label on its bottom edge, and cut marks in the margins. A card without
/// art gets a grey card with its name.
///
/// Core Graphics and Core Text only, so iOS and the Mac print the same file.
/// Pages are drawn top-down, as `ProxySheetLayout` measures them. Nonisolated,
/// so the pages can be drawn away from the main actor.
nonisolated enum ProxyPDFRenderer {
    private nonisolated enum Constants {
        static let cutMarkWidth: CGFloat = 0.5
        static let cutMarkGrey: CGFloat = 0.45
        static let placeholderGrey: CGFloat = 0.9
        static let placeholderBorderGrey: CGFloat = 0.5
        static let placeholderBorderWidth: CGFloat = 0.5
        static let nameFontSize: CGFloat = 14
        static let nameInset: CGFloat = 12
        static let labelFontSize: CGFloat = 5
        static let labelHorizontalPadding: CGFloat = 3
        static let labelVerticalPadding: CGFloat = 1
        static let labelBottomInset: CGFloat = 4
        static let labelOpacity: CGFloat = 0.7
        static let black: CGFloat = 0
        static let white: CGFloat = 1
        static let opaque: CGFloat = 1
    }

    static func render(
        _ copies: [ProxyCopy],
        paper: PaperSize,
        images: [URL: CGImage],
        playtestLabel: String
    ) -> Data {
        let layout = ProxySheetLayout(paper: paper)
        var mediaBox = CGRect(origin: .zero, size: layout.paper)
        let data = NSMutableData()
        guard let consumer = CGDataConsumer(data: data),
              let context = CGContext(consumer: consumer, mediaBox: &mediaBox, nil) else { return Data() }
        for page in ProxySheetLayout.pages(of: copies) {
            context.beginPDFPage(nil)
            context.translateBy(x: .zero, y: mediaBox.height)
            context.scaleBy(x: 1, y: -1)
            for (index, copy) in page.enumerated() {
                let rect = layout.cardRect(at: index)
                if let bitmap = copy.imageBaseURL.flatMap({ images[$0] }) {
                    withUpwardY(in: rect, context: context) { context.draw(bitmap, in: $0) }
                } else {
                    drawPlaceholder(named: copy.name, in: rect, context: context)
                }
                drawLabel(playtestLabel, in: rect, context: context)
            }
            drawCutMarks(layout.cutMarks, in: context)
            context.endPDFPage()
        }
        context.closePDF()
        return data as Data
    }

    private static func drawPlaceholder(named name: String, in rect: CGRect, context: CGContext) {
        context.setFillColor(CGColor(gray: Constants.placeholderGrey, alpha: Constants.opaque))
        context.fill(rect)
        context.setStrokeColor(CGColor(gray: Constants.placeholderBorderGrey, alpha: Constants.opaque))
        context.setLineWidth(Constants.placeholderBorderWidth)
        context.stroke(rect)

        let style = centeredParagraph()
        let text = NSAttributedString(string: name, attributes: [
            NSAttributedString.Key(kCTFontAttributeName as String): boldSystemFont(size: Constants.nameFontSize),
            NSAttributedString.Key(kCTForegroundColorAttributeName as String): CGColor(gray: Constants.black, alpha: Constants.opaque),
            NSAttributedString.Key(kCTParagraphStyleAttributeName as String): style,
        ])
        let bounds = rect.insetBy(dx: Constants.nameInset, dy: Constants.nameInset)
        let framesetter = CTFramesetterCreateWithAttributedString(text)
        let fitted = CTFramesetterSuggestFrameSizeWithConstraints(framesetter, CFRange(), nil, bounds.size, nil)
        let textRect = CGRect(x: bounds.minX, y: bounds.midY - fitted.height / 2, width: bounds.width, height: fitted.height)
        withUpwardY(in: textRect, context: context) { upward in
            let frame = CTFramesetterCreateFrame(framesetter, CFRange(), CGPath(rect: upward, transform: nil), nil)
            CTFrameDraw(frame, context)
        }
    }

    private static func drawLabel(_ label: String, in rect: CGRect, context: CGContext) {
        let text = NSAttributedString(string: label.uppercased(), attributes: [
            NSAttributedString.Key(kCTFontAttributeName as String): boldSystemFont(size: Constants.labelFontSize),
            NSAttributedString.Key(kCTForegroundColorAttributeName as String): CGColor(gray: Constants.white, alpha: Constants.opaque),
        ])
        let line = CTLineCreateWithAttributedString(text)
        var ascent: CGFloat = .zero
        var descent: CGFloat = .zero
        let width = CGFloat(CTLineGetTypographicBounds(line, &ascent, &descent, nil))
        let height = ascent + descent
        let background = CGRect(
            x: rect.midX - width / 2 - Constants.labelHorizontalPadding,
            y: rect.maxY - Constants.labelBottomInset - height - Constants.labelVerticalPadding * 2,
            width: width + Constants.labelHorizontalPadding * 2,
            height: height + Constants.labelVerticalPadding * 2
        )
        let radius = background.height / 2
        context.setFillColor(CGColor(gray: Constants.black, alpha: Constants.labelOpacity))
        context.addPath(CGPath(roundedRect: background, cornerWidth: radius, cornerHeight: radius, transform: nil))
        context.fillPath()
        withUpwardY(in: background, context: context) { upward in
            context.textPosition = CGPoint(
                x: upward.minX + Constants.labelHorizontalPadding,
                y: upward.minY + Constants.labelVerticalPadding + descent
            )
            CTLineDraw(line, context)
        }
    }

    private static func drawCutMarks(_ marks: [ProxySheetLayout.CutMark], in context: CGContext) {
        context.setStrokeColor(CGColor(gray: Constants.cutMarkGrey, alpha: Constants.opaque))
        context.setLineWidth(Constants.cutMarkWidth)
        for mark in marks {
            context.move(to: mark.from)
            context.addLine(to: mark.to)
        }
        context.strokePath()
    }

    /// Images and Core Text draw with y pointing up; this flips the page back
    /// inside `rect` only, so they come out upright where the layout put them.
    private static func withUpwardY(in rect: CGRect, context: CGContext, draw: (CGRect) -> Void) {
        context.saveGState()
        context.translateBy(x: .zero, y: rect.minY + rect.maxY)
        context.scaleBy(x: 1, y: -1)
        context.textMatrix = .identity
        draw(rect)
        context.restoreGState()
    }

    private static func boldSystemFont(size: CGFloat) -> CTFont {
        CTFontCreateUIFontForLanguage(.emphasizedSystem, size, nil)
            ?? CTFontCreateWithName("Helvetica-Bold" as CFString, size, nil)
    }

    private static func centeredParagraph() -> CTParagraphStyle {
        var alignment = CTTextAlignment.center
        return withUnsafePointer(to: &alignment) { pointer in
            let setting = CTParagraphStyleSetting(
                spec: .alignment,
                valueSize: MemoryLayout<CTTextAlignment>.size,
                value: pointer
            )
            return CTParagraphStyleCreate([setting], 1)
        }
    }
}
