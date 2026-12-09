import Testing
@testable import Deckmaster

struct PlayerIDFormatTests {
    @Test(arguments: [
        ("2847193", "2847193"),
        (" 284 7193 ", "2847193"),
        ("284-7193", "2847193"),
        ("٢٨٤", nil),
        ("", nil),
        ("abc", nil),
    ] as [(String, String?)])
    func keepsOnlyASCIIDigits(text: String, expected: String?) {
        #expect(PlayerIDFormat.normalized(text) == expected)
    }
}
