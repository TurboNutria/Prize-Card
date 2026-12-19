import CoreGraphics
import Testing
@testable import Deckmaster

struct PrintedCardCluesTests {
    @Test func readsTheModernStrip() {
        let clues = PrintedCardClues.parse(["Masquerain", "HP 110", "J DLR EN 003/103", "Illus. Kazumasa Yasukuni"])

        #expect(clues.setCode == "DLR")
        #expect(clues.number == CardNumber("3"))
        #expect(clues.officialCount == 103)
        #expect(clues.regulationMark == "J")
        #expect(clues.normalizedLines.first == "masquerain")
    }

    @Test(arguments: ["DLREN 003 / 103", "DLR EN O03/1O3"])
    func toleratesOCRNoise(line: String) {
        let clues = PrintedCardClues.parse([line])
        #expect(clues.setCode == "DLR")
        #expect(clues.number == CardNumber("3"))
        #expect(clues.officialCount == 103)
    }

    @Test(arguments: ["G SVI ES 003/198", "G SVI FR 003/198", "G SVI DE 003/198", "G SVI IT 003/198", "G SVI PT 003/198", "G SVIES 003/198"])
    func readsStripsInEveryPrintedLanguage(line: String) {
        let clues = PrintedCardClues.parse(["Pikachu", line])
        #expect(clues.setCode == "SVI")
        #expect(clues.regulationMark == "G")
        #expect(clues.number == CardNumber("3"))
        #expect(clues.officialCount == 198)
    }

    @Test func rulesTextIsNotACode() {
        let clues = PrintedCardClues.parse(["Roba 2 cartas por en tu turno", "G SVI ES", "003/198"])
        #expect(clues.setCodes == ["SVI"])
    }

    @Test func theCodeBesideTheNumberComesFirst() {
        let clues = PrintedCardClues.parse(["PAR ES", "G SVI ES 003/198"])
        #expect(clues.setCodes == ["SVI", "PAR"])
    }

    @Test func readsNumberAloneOnOlderCards() {
        let clues = PrintedCardClues.parse(["Boss's Orders", "189/202"])

        #expect(clues.setCode == nil)
        #expect(clues.number == CardNumber("189"))
        #expect(clues.officialCount == 202)
    }

    @Test func guideSelectsOneStripRegardlessOfRecognitionOrder() {
        let viewport = CGRect(x: 0, y: 0, width: 400, height: 800)
        let fragments: [PrintedCardClues.Fragment] = [
            ("G OBF EN", CGRect(x: 80, y: 500, width: 70, height: 15)),
            ("049/197", CGRect(x: 160, y: 500, width: 64, height: 15)),
            ("30/114", CGRect(x: 150, y: 220, width: 70, height: 15))
        ]
        let upper = CGRect(x: 40, y: 200, width: 320, height: 64)
        let lower = upper.offsetBy(dx: 0, dy: 280)
        let older = PrintedCardClues.parse(PrintedCardClues.cameraLines(fragments, viewport: viewport, guide: upper))
        #expect(older.number == CardNumber("30"))
        #expect(older.setCode == nil)
        let newer = PrintedCardClues.parse(PrintedCardClues.cameraLines(fragments.reversed(), viewport: viewport, guide: lower))
        #expect(newer.number == CardNumber("49"))
        #expect(newer.setCode == "OBF")
        #expect(PrintedCardClues.cameraLines(fragments, viewport: viewport).isEmpty)
    }

    @Test func keepsLetterPrefixes() {
        let clues = PrintedCardClues.parse(["LOR EN TG01/TG30"])
        #expect(clues.number?.key == "TG1")
        #expect(clues.officialCount == 30)
    }

    @Test func nearbyFractionDoesNotHideThePromoInTheGuide() {
        let fragments: [PrintedCardClues.Fragment] = [
            ("G SVP EN 085", CGRect(x: 120, y: 210, width: 140, height: 22)),
            ("30/114", CGRect(x: 120, y: 550, width: 80, height: 22))
        ]
        let lines = PrintedCardClues.cameraLines(fragments,
                                                 viewport: CGRect(x: 0, y: 0, width: 400, height: 800),
                                                 guide: CGRect(x: 40, y: 200, width: 320, height: 64))
        let clues = PrintedCardClues.parse(lines)
        #expect(clues.setCode == "SVP")
        #expect(clues.number == CardNumber("85"))
    }

    @Test(arguments: ["G SVP EN 085", "G SVPEN 085", "G SVP ES O85"])
    func readsAPromoStripWithoutACount(line: String) {
        let clues = PrintedCardClues.parse(["Pikachu", line])
        #expect(clues.setCode == "SVP")
        #expect(clues.regulationMark == "G")
        #expect(clues.number == CardNumber("85"))
        #expect(clues.officialCount == nil)
    }

    @Test(arguments: [("D SWSH001", "SWSH1"), ("SWSH 0O1", "SWSH1"), ("SWSH-001", "SWSH1"), ("SM217", "SM217"), ("XY01", "XY1"), ("BW95", "BW95"), ("HGSS01", "HGSS1")])
    func readsPrefixedPromoNumbers(line: String, key: String) {
        let clues = PrintedCardClues.parse(["Pikachu", line])
        #expect(clues.number?.key == key)
        #expect(clues.officialCount == nil)
    }

    @Test func aSlashNumberBeatsAPromoLookalike() {
        let clues = PrintedCardClues.parse(["Discard 2 cards por EN 30", "G SVI EN 003/198"])
        #expect(clues.setCode == "SVI")
        #expect(clues.number == CardNumber("3"))
    }

    @Test(arguments: [
        ["G SVP EN", "085"], ["SVP", "ES", "O85"], ["SVP", "EN 085"],
        ["SVP-085"], ["SVP085"], ["SVPEN085"], ["SVP 085"], ["SVP EN", "085 ★"]
    ])
    func readsFragmentedPromoStrips(lines: [String]) {
        let clues = PrintedCardClues.parse(["This attack does 20 more damage.", "HP 110"] + lines)
        #expect(clues.setCode == "SVP")
        #expect(clues.number == CardNumber("85"))
        #expect(clues.officialCount == nil)
    }

    @Test(arguments: ["G SVP EN 085", "D SWSH085"])
    func attackTextCannotHideAPromo(strip: String) {
        let clues = PrintedCardClues.parse(["This attack does 20 more damage.", strip])
        #expect(clues.number?.value == 85)
    }

    @Test(arguments: ["G SVE EN 003", "SVEEN 003"])
    func otherBareStripsStillMatch(line: String) {
        let clues = PrintedCardClues.parse([line])
        #expect(clues.setCode == "SVE")
        #expect(clues.number == CardNumber("3"))
    }

    @Test func aLegacyPromoPrefixMayBeSeparate() {
        let clues = PrintedCardClues.parse(["D SWSH", "O01"])
        #expect(clues.number == CardNumber("SWSH1"))
    }

    @Test func onlyNumbersAlongsideThePromoCodeAreConsidered() {
        let fragments = [
            ("120", CGRect(x: 80, y: 30, width: 30, height: 15)),
            ("G SVP EN", CGRect(x: 10, y: 100, width: 60, height: 10)),
            ("110", CGRect(x: 220, y: 100, width: 30, height: 10))
        ]
        #expect(PrintedCardClues.parse(PrintedCardClues.cameraLines(fragments)).number == nil)

        let strip = ("085", CGRect(x: 80, y: 103, width: 30, height: 10))
        let lines = PrintedCardClues.cameraLines([strip] + fragments)
        #expect(PrintedCardClues.parse(lines).number == CardNumber("85"))
    }

    @Test func oneObservationCanContainSeveralLines() {
        let block = CGRect(x: 10, y: 100, width: 100, height: 15)
        let lines = PrintedCardClues.cameraLines([("G SVP EN", block), ("085", block)])
        #expect(PrintedCardClues.parse(lines).number == CardNumber("85"))
    }

    @Test(arguments: [
        ["This attack does 20 more damage."], ["085"], ["HP 110", "50", "SVP EN"],
        ["SVP EN", "085", "120"], ["SVP EN", "OOO"], ["G SVI EN", "120"]
    ])
    func unrelatedOrAmbiguousDigitsAreNotPromoNumbers(lines: [String]) {
        #expect(PrintedCardClues.parse(lines).number == nil)
    }

    @Test func attackDamageIsNotANumber() {
        let clues = PrintedCardClues.parse(["Bug Out 50×", "Weakness ×2", "HP 110"])
        #expect(clues.number == nil)
        #expect(clues.setCode == nil)
    }

    @Test func nothingReadIsEmpty() {
        #expect(PrintedCardClues.parse([]).isEmpty)
    }
}
