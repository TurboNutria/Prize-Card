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

    @Test func keepsLetterPrefixes() {
        let clues = PrintedCardClues.parse(["LOR EN TG01/TG30"])
        #expect(clues.number?.key == "TG1")
        #expect(clues.officialCount == 30)
    }

    @Test(arguments: ["G SVP EN 085", "G SVPEN 085", "G SVP ES O85"])
    func readsAPromoStripWithoutACount(line: String) {
        let clues = PrintedCardClues.parse(["Pikachu", line])
        #expect(clues.setCode == "SVP")
        #expect(clues.regulationMark == "G")
        #expect(clues.number == CardNumber("85"))
        #expect(clues.officialCount == nil)
    }

    @Test(arguments: [("D SWSH001", "SWSH1"), ("SWSH 0O1", "SWSH1"), ("SM217", "SM217"), ("XY01", "XY1"), ("BW95", "BW95"), ("HGSS01", "HGSS1")])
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

    @Test func attackDamageIsNotANumber() {
        let clues = PrintedCardClues.parse(["Bug Out 50×", "Weakness ×2", "HP 110"])
        #expect(clues.number == nil)
        #expect(clues.setCode == nil)
    }

    @Test func nothingReadIsEmpty() {
        #expect(PrintedCardClues.parse([]).isEmpty)
    }
}
