import CoreGraphics
import CoreText
import Foundation

/// Draw the PTCGL lines as selectable text. A typical list fits in one column,
/// and even 60 distinct cards fit on a single sheet in two columns.
nonisolated enum DeckPDFRenderer {
    private enum Layout {
        static let margin: CGFloat = 36
        static let gutter: CGFloat = 20
        static let listTop: CGFloat = 170
        static let minimumRowHeight: CGFloat = 17
        static let maximumRowHeight: CGFloat = 21
    }

    static func render(
        deckName: String, listText: String, playerName: String, playerID: String, birthYear: String,
        paper: PaperSize = .regionDefault()
    ) -> Data? {
        var page = CGRect(origin: .zero, size: paper.size)
        let data = NSMutableData()
        guard let consumer = CGDataConsumer(data: data),
              let context = CGContext(consumer: consumer, mediaBox: &page, nil) else { return nil }

        let width = page.width - 2 * Layout.margin
        let height = page.height - Layout.listTop - Layout.margin
        let capacity = Int(height / Layout.minimumRowHeight)
        let lines = listText.split(whereSeparator: \.isNewline)
        guard !lines.isEmpty else { return nil }
        let columns = lines.count > capacity ? 2 : 1
        let columnWidth = columns == 1 ? width : (width - Layout.gutter) / 2
        let rowHeight = columns == 1 ? min(Layout.maximumRowHeight, height / CGFloat(lines.count)) : Layout.minimumRowHeight
        let fontSize: CGFloat = columns == 1 ? 12 : 10.5
        var index = 0
        while index < lines.count {
            context.beginPDFPage(nil)
            context.textMatrix = .identity
            drawHeader(deckName: deckName, playerName: playerName, playerID: playerID, birthYear: birthYear, page: page, in: context)
            for column in 0..<columns {
                let x = Layout.margin + CGFloat(column) * (columnWidth + Layout.gutter)
                // Balance the columns on the last page.
                let columnsLeft = columns - column
                let rows = min(capacity, (lines.count - index + columnsLeft - 1) / columnsLeft)
                for row in 0..<rows {
                    guard index < lines.count else { break }
                    let line = lines[index]
                    // Only the section headings and total start without a quantity.
                    let heading = line.first?.isNumber != true
                    if heading && row == rows - 1 && index + 1 < lines.count { break }
                    let y = page.height - Layout.listTop - CGFloat(row + 1) * rowHeight
                    if heading || row.isMultiple(of: 2) {
                        context.setFillColor(gray: heading ? 0.88 : 0.97, alpha: 1)
                        context.fill(CGRect(x: x, y: y, width: columnWidth, height: rowHeight))
                    }
                    let baseline = y + (rowHeight - fontSize * 0.7) / 2
                    draw(String(line), x: x + 6, y: baseline, width: columnWidth - 12,
                         size: fontSize, bold: heading, in: context)
                    index += 1
                }
            }
            context.endPDFPage()
        }
        context.closePDF()
        return data as Data
    }

    private static func drawHeader(deckName: String, playerName: String, playerID: String, birthYear: String, page: CGRect, in context: CGContext) {
        let x = Layout.margin
        let width = page.width - 2 * x
        let yearX = x + width * 0.65
        draw("Pokémon TCG Decklist", x: x, y: page.height - 44, width: width, size: 11, bold: true, in: context)
        draw(deckName, x: x, y: page.height - 71, width: width, size: 22, bold: true, in: context)
        draw("Full name", x: x, y: page.height - 94, width: width, size: 10, in: context)
        draw(playerName, x: x, y: page.height - 113, width: width, size: 15, bold: true, in: context)
        draw("Play! Pokémon Player ID", x: x, y: page.height - 134, width: yearX - x, size: 10, in: context)
        draw(playerID, x: x, y: page.height - 153, width: yearX - x - 12, size: 15, bold: true, in: context)
        draw("Birth year", x: yearX, y: page.height - 134, width: width * 0.35, size: 10, in: context)
        draw(birthYear, x: yearX, y: page.height - 153, width: width * 0.35, size: 15, bold: true, in: context)
    }

    /// Keep a long name and its printing together without clipping the collector number.
    private static func draw(
        _ text: String, x: CGFloat, y: CGFloat, width: CGFloat,
        size: CGFloat, bold: Bool = false, in context: CGContext
    ) {
        let font = CTFontCreateWithName((bold ? "Helvetica-Bold" : "Helvetica") as CFString, size, nil)
        let line = CTLineCreateWithAttributedString(NSAttributedString(string: text, attributes: [
            NSAttributedString.Key(kCTFontAttributeName as String): font,
        ]))
        let length = CGFloat(CTLineGetTypographicBounds(line, nil, nil, nil))
        context.saveGState()
        context.setFillColor(gray: 0, alpha: 1)
        context.translateBy(x: x, y: y)
        if length > width { context.scaleBy(x: width / length, y: 1) }
        context.textPosition = .zero
        CTLineDraw(line, context)
        context.restoreGState()
    }
}
