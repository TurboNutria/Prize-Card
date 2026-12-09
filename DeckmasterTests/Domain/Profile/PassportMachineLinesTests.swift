import Foundation
import Testing
@testable import Deckmaster

struct PassportMachineLinesTests {
    private let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        return calendar
    }()

    @Test func bothLinesAreFilledToTheSameWidth() throws {
        let since = try #require(calendar.date(from: DateComponents(year: 2026, month: 8, day: 22)))
        let lines = PassportMachineLines.lines(
            name: "Alex Romero",
            playerID: "2847193",
            record: WinLossRecord(wins: 142, losses: 88, ties: 9),
            since: since,
            calendar: calendar
        )
        #expect(lines == [
            "P<PRZ<ALEX<ROMERO<<<<<<<<<<<<<<<",
            "2847193<<142W088L009T<<260822<<<",
        ])
    }

    @Test func leftOutFieldsLeaveNoGap() {
        let lines = PassportMachineLines.lines(name: "Ash", playerID: nil, record: nil, since: nil)
        #expect(lines[1] == String(repeating: "<", count: PassportMachineLines.Constants.width))
    }

    @Test(arguments: [
        ("Àlex  Romero-Gil", "ALEX<ROMERO<GIL"),
        ("  Núria ", "NURIA"),
        ("小林", ""),
    ])
    func namesBecomeCapitalsWithoutAccents(name: String, expected: String) {
        #expect(PassportMachineLines.machineText(name) == expected)
    }

    @Test func aLongNameIsCut() {
        let lines = PassportMachineLines.lines(name: String(repeating: "A", count: 50), playerID: nil, record: nil, since: nil)
        #expect(lines[0].count == PassportMachineLines.Constants.width)
    }
}
