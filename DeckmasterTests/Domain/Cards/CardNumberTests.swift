import Testing
@testable import Deckmaster

struct CardNumberTests {
    @Test(arguments: [
        ("001", "1"),
        (" 185 ", "185"),
        ("000", "0"),
        ("SM217", "SM217"),
        ("TG01", "TG1"),
        ("swsh001", "SWSH1"),
        ("55a", "55A"),
        ("CC27", "CC27"),
        ("FOUR", "FOUR"),
        ("SV-P", "SV-P"),
        ("1/102", "1/102"),
    ])
    func normalizesKey(raw: String, key: String) {
        #expect(CardNumber(raw).key == key)
    }

    @Test func splitsPrefixNumberAndSuffix() {
        let number = CardNumber("xy98a")
        #expect(number.prefix == "XY")
        #expect(number.value == 98)
        #expect(number.suffix == "A")
    }

    @Test func leadingZerosDoNotMatter() {
        #expect(CardNumber("011") == CardNumber("11"))
        #expect(Set([CardNumber("TG01"), CardNumber("TG1")]).count == 1)
    }

    @Test func prefixMatters() {
        #expect(CardNumber("SM217") != CardNumber("217"))
        #expect(CardNumber("SM217").value == CardNumber("217").value)
    }

    @Test func numbersWithoutDigitsHaveNoValue() {
        #expect(CardNumber("ONE").value == nil)
    }
}
