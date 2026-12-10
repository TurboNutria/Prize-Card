import Testing
@testable import Deckmaster

struct HingePostureTests {
    @Test func halfOpenTellsLaptopFromBookByTheWindowsShape() {
        #expect(HingePosture(fold: .halfOpen, isTall: true) == .laptop)
        #expect(HingePosture(fold: .halfOpen, isTall: false) == .book)
    }

    @Test func otherFoldsIgnoreTheShape() {
        for isTall in [true, false] {
            #expect(HingePosture(fold: .open, isTall: isTall) == .flat)
            #expect(HingePosture(fold: .closed, isTall: isTall) == .closed)
            #expect(HingePosture(fold: .none, isTall: isTall) == .none)
        }
    }
}
