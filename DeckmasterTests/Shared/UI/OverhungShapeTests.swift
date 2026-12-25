import SwiftUI
import Testing
@testable import Deckmaster

struct OverhungShapeTests {
    private let frame = CGRect(x: 0, y: 0, width: 300, height: 200)

    @Test func theShapeStartsBelowWhatStandsProudOfIt() {
        let shape = OverhungShape(base: .containerRect, overhang: 60)
        #expect(shape.path(in: frame).boundingRect == CGRect(x: 0, y: 60, width: 300, height: 140))
    }

    @Test func withNothingProudOfItTheShapeFillsItsFrame() {
        let shape = OverhungShape(base: .containerRect, overhang: .zero)
        #expect(shape.path(in: frame).boundingRect == frame)
    }

    @Test func anInsetShrinksThePaneAndKeepsWhereItStarts() {
        let shape = OverhungShape(base: .containerRect, overhang: 60).inset(by: 10)
        #expect(shape.path(in: frame).boundingRect == CGRect(x: 10, y: 70, width: 280, height: 120))
    }
}
