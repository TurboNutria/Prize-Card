import CoreGraphics
import Testing
@testable import Deckmaster

struct HingePostureTests {
    private let wide = CGSize(width: 951, height: 669)
    private let tall = CGSize(width: 669, height: 951)

    @Test func halfOpenTellsLaptopFromBookByTheInnerScreensShape() {
        #expect(HingePosture(fold: .halfOpen, windowSize: tall) == .laptop)
        #expect(HingePosture(fold: .halfOpen, windowSize: wide) == .book)
    }

    @Test func otherFoldsIgnoreTheWindow() {
        for size in [wide, tall] {
            #expect(HingePosture(fold: .ajar, windowSize: size) == .tent)
            #expect(HingePosture(fold: .open, windowSize: size) == .flat)
            #expect(HingePosture(fold: .closed, windowSize: size) == .closed)
            #expect(HingePosture(fold: .none, windowSize: size) == .none)
        }
    }

    @Test func halfOpenOnTheOuterScreenIsStillClosed() {
        let cover = CGSize(width: 678, height: 466)
        #expect(HingePosture(fold: .halfOpen, windowSize: cover, coverSize: cover) == .closed)
        #expect(HingePosture(fold: .halfOpen, windowSize: wide, coverSize: cover) == .book)
    }
}
