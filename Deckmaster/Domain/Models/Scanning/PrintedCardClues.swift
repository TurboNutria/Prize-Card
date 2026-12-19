import CoreGraphics
import Foundation

/// What the camera read from a card, reduced to what identifies it.
///
/// Modern cards print a strip at the bottom: regulation mark, set code with
/// language and number over the official count ("J DLR EN 003/103",
/// "G SVI ES 003/198"). Older cards only print the number ("185/193"),
/// so the name helps. Promos have no official count: newer ones print the
/// code with a bare number ("G SVP EN 085"), older ones a prefixed number
/// ("SWSH001", "SM217").
nonisolated struct PrintedCardClues: Equatable, Sendable {
    /// Every code that looks like the strip's, most likely first.
    /// Text in the card's own language can look like a code too ("POR EN"),
    /// so the matcher keeps the first one the catalog knows.
    var setCodes: [String]
    var number: CardNumber?
    var officialCount: Int?
    var regulationMark: String?
    /// A number assembled from separate OCR fragments needs confirmation.
    var isInferred = false
    private var lines: [String] = []

    /// Name normalization is only needed when the strip doesn't settle the printing.
    var normalizedLines: [String] {
        lines.map(NameNormalizer.normalize).filter { !$0.isEmpty }
    }

    /// Older cards may only show a year, an illustrator and a number at the foot.
    /// A year in rules text or two different copyright dates cannot settle a tie.
    var copyrightYear: Int? {
        let years = Set(lines.compactMap { line -> Int? in
            guard let match = line.uppercased().firstMatch(of: Self.copyrightPattern) else { return nil }
            return Int(match.1)
        })
        return years.count == 1 ? years.first : nil
    }

    nonisolated(unsafe) private static let copyrightPattern = /(?:©\s*|^\s*)((?:19|20)[0-9]{2})\s*POK[ÉE]MON\b/

    init(setCodes: [String] = [], number: CardNumber? = nil, officialCount: Int? = nil, regulationMark: String? = nil) {
        self.setCodes = setCodes
        self.number = number
        self.officialCount = officialCount
        self.regulationMark = regulationMark
    }

    var setCode: String? {
        setCodes.first
    }

    var isEmpty: Bool {
        setCodes.isEmpty && number == nil && normalizedLines.isEmpty
    }

    typealias Fragment = (text: String, bounds: CGRect)

    /// A binder page can show several cards. Prefer the strip in the brackets.
    /// When the whole card is visible, accept a single number away from the
    /// edges of the preview. Never combine it with another card's code or year.
    static func cameraLines(_ fragments: [Fragment], viewport: CGRect = .zero, guide: CGRect = .zero) -> [String] {
        let numbers = fragments.indices.filter { index in
            let text = fragments[index].text
            return text.contains("/") && text.uppercased().firstMatch(of: numberPattern) != nil
        }
        let target = guide.insetBy(dx: 0, dy: -guide.height / 2)
        var choices = numbers.filter { target.contains(center(of: fragments[$0].bounds)) }
        if choices.isEmpty, !numbers.isEmpty {
            // Don't let a nearby fraction override a promo under the guide.
            let hasPromo = fragments.contains { fragment in
                guard target.contains(center(of: fragment.bounds)) else { return false }
                let text = fragment.text.uppercased()
                return text.wholeMatch(of: promoPrefixPattern) != nil ||
                    text.firstMatch(of: promoStripPattern) != nil || text.firstMatch(of: promoNumberPattern) != nil
            }
            if !hasPromo {
                let interior = viewport.insetBy(dx: viewport.width * 0.05, dy: viewport.height * 0.08)
                choices = numbers.filter { viewport.isEmpty || interior.contains(center(of: fragments[$0].bounds)) }
            }
        }
        guard choices.count <= 1 else { return [] }

        return fragments.indices.compactMap { index in
            let (text, bounds) = fragments[index]
            if numbers.contains(index) { return index == choices.first ? text : nil }
            if let chosen = choices.first {
                let strip = fragments[chosen].bounds
                let tolerance = 2 * max(strip.height, bounds.height)
                if abs(strip.midY - bounds.midY) > tolerance {
                    let upper = text.uppercased()
                    if upper.wholeMatch(of: codePattern) != nil || upper.firstMatch(of: copyrightPattern) != nil {
                        return nil
                    }
                }
            }
            // Only keep detached digits beside a promo prefix. Damage and HP
            // can look identical elsewhere on the card.
            guard text.contains(where: \.isNumber),
                  text.uppercased().wholeMatch(of: isolatedDigitsPattern) != nil else { return text }
            let besidePrefix = fragments.contains { other, prefix in
                // VisionKit may also split one observation across newlines.
                let height = max(bounds.height, prefix.height)
                let beside = abs(bounds.midY - prefix.midY) <= height &&
                    bounds.midX > prefix.midX && bounds.minX - prefix.maxX <= 4 * height
                guard beside || bounds == prefix else { return false }
                return other.uppercased().wholeMatch(of: promoPrefixPattern) != nil
            }
            return besidePrefix ? text : nil
        }
    }

    private static func center(of rect: CGRect) -> CGPoint {
        CGPoint(x: rect.midX, y: rect.midY)
    }

    static func parse(_ lines: [String]) -> PrintedCardClues {
        var clues = PrintedCardClues()
        clues.lines = lines
        let texts = lines.map { $0.trimmingCharacters(in: .whitespaces).uppercased() }
        var otherCodes: [String] = []
        for text in texts {
            let numberMatch = text.contains("/") ? text.firstMatch(of: numberPattern) : nil
            if clues.number == nil, let numberMatch {
                clues.number = CardNumber(fixingDigits(String(numberMatch.1)))
                clues.officialCount = Int(fixingDigits(String(numberMatch.2)).filter(\.isNumber))
            }
            // A code counts beside a number, or alone on its line: never inside rules text.
            let isStrip = numberMatch != nil
            let codeMatch = isStrip ? text.firstMatch(of: codePattern) : text.wholeMatch(of: codePattern)
            guard let codeMatch else { continue }
            let code = String(codeMatch.2)
            if isStrip {
                if !clues.setCodes.contains(code) { clues.setCodes.append(code) }
            } else if !otherCodes.contains(code) {
                otherCodes.append(code)
            }
            if clues.regulationMark == nil, let mark = codeMatch.1 { clues.regulationMark = String(mark) }
        }
        clues.setCodes += otherCodes.filter { !clues.setCodes.contains($0) }
        if clues.number == nil { clues.readPromoNumber(in: texts) }
        return clues
    }

    /// "003/103", "TG01/TG30", "185 / 193"; OCR may read zeros as O.
    nonisolated(unsafe) private static let numberPattern = /\b([A-Z]{0,4}[0-9O]{1,3}[A-Z]?)\s*\/\s*([A-Z]{0,4}[0-9O]{1,3})\b/

    /// A real number/count always wins. Check complete identifiers before
    /// trying to join fragments, regardless of the order VisionKit reports them.
    private mutating func readPromoNumber(in texts: [String]) {
        for text in texts where text.contains(where: \.isNumber) {
            if let strip = text.firstMatch(of: Self.promoStripPattern) {
                setCodes = [String(strip.2)]
                regulationMark = strip.1.map(String.init)
                number = CardNumber(Self.fixingDigits(String(strip.3)))
                return
            }
            if let promo = text.firstMatch(of: Self.promoNumberPattern) {
                setCodes = []
                number = CardNumber(String(promo.1) + Self.fixingDigits(String(promo.2)))
                return
            }
        }

        let prefixes = texts.compactMap { $0.wholeMatch(of: Self.promoPrefixPattern) }
        guard !prefixes.isEmpty else {
            // A whole strip from another set may also lack a count. Two-letter
            // codes need a space so "does 20" cannot read as DO, ES, 20.
            for text in texts {
                if let strip = text.wholeMatch(of: Self.bareStripPattern) {
                    setCodes = [String(strip.2)]
                    regulationMark = strip.1.map(String.init)
                    number = CardNumber(Self.fixingDigits(String(strip.3)))
                    return
                }
            }
            return
        }
        guard prefixes.count == 1, let strip = prefixes.first else {
            setCodes = []
            return
        }
        let prefix = String(strip.2)
        let modern = prefix == "SVP" || prefix == "MEP"
        if modern {
            setCodes = [prefix]
            regulationMark = strip.1.map(String.init)
        }
        // Never use arbitrary HP or damage figures. Modern promos print three
        // digits, and two plausible numbers in view are ambiguous.
        let digits = texts.compactMap { text -> String? in
            guard let match = text.wholeMatch(of: Self.isolatedDigitsPattern),
                  !modern || match.1.count == 3, match.1.contains(where: \.isNumber) else { return nil }
            return Self.fixingDigits(String(match.1))
        }
        guard digits.count == 1, let value = digits.first else { return }
        if !modern { setCodes = [] }
        number = CardNumber(modern ? value : prefix + value)
        isInferred = true
    }

    /// The small language label sometimes disappears or runs into the number.
    nonisolated(unsafe) private static let promoStripPattern = /(?:\b([D-Z])\s+)?\b(SVP|MEP)(?:\s*(?:EN|ES|FR|DE|IT|PT)(?:-BR)?)?[\s-]*([0-9O]{1,3})\b/
    nonisolated(unsafe) private static let bareStripPattern = /(?:([D-Z])\s+)?([A-Z][A-Z0-9]{2,3}|[A-Z][A-Z0-9](?=\s))\s*(?:EN|ES|FR|DE|IT|PT)(?:-BR)?\s+([0-9O]{1,3})/
    nonisolated(unsafe) private static let promoPrefixPattern = /(?:([D-Z])\s+)?(SVP|MEP|SWSH|HGSS|SM|XY|BW|DP)(?:\s*(?:EN|ES|FR|DE|IT|PT)(?:-BR)?)?/
    nonisolated(unsafe) private static let isolatedDigitsPattern = /(?:(?:EN|ES|FR|DE|IT|PT)(?:-BR)?\s*)?([0-9O]{2,3})(?:\s*[★☆])?/

    /// "SWSH001", "SM217", "XY01", "BW01", "DP01", "HGSS01": the black star
    /// promos from Diamond & Pearl to Sword & Shield.
    nonisolated(unsafe) private static let promoNumberPattern = /\b(SWSH|HGSS|SM|XY|BW|DP)[\s-]*([0-9O]{1,3})\b/

    /// "J DLR EN" or "DLREN": an optional regulation mark, the code, then the
    /// language the card was printed in. Set codes are the same in every language.
    nonisolated(unsafe) private static let codePattern = /(?:\b([D-Z])\s+)?\b([A-Z][A-Z0-9]{1,3})\s?(?:EN|ES|FR|DE|IT|PT)(?:-BR)?\b/

    private static func fixingDigits(_ token: String) -> String {
        // Only the digit run is fixed, so prefixes like "TG" keep their letters.
        guard let range = token.firstRange(of: /[0-9O]+/) else { return token }
        return token.replacingCharacters(in: range, with: token[range].replacing("O", with: "0"))
    }
}
