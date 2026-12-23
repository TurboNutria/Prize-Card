import SwiftUI
import Testing
@testable import Deckmaster

@MainActor
struct CardRowsLayoutTests {
    @Test func resizingKeepsTheLastRowInTheScrollContent() {
        let grid = CardRowsLayout(minimumWidth: 100, columnSpacing: 12, rowSpacing: 16) {
            ForEach(0..<7) { _ in
                Color.black.aspectRatio(0.5, contentMode: .fit)
            }
        }
        let renderer = ImageRenderer(content: grid)
        // Three columns, then two, then a single card narrower than the preset.
        for (width, height): (CGFloat, CGFloat) in [(324, 632), (212, 848), (80, 1216), (324, 632)] {
            renderer.proposedSize = ProposedViewSize(width: width, height: nil)
            #expect(renderer.uiImage?.size == CGSize(width: width, height: height))
        }
    }

    @Test func rowsClearTheTallestLabelInEachRow() {
        let grid = CardRowsLayout(minimumWidth: 100, columnSpacing: 12, rowSpacing: 16) {
            Color.black.frame(height: 180)
            Color.black.frame(height: 150)
            Color.black.frame(height: 150)
        }
        let renderer = ImageRenderer(content: grid)
        renderer.proposedSize = ProposedViewSize(width: 212, height: nil)
        #expect(renderer.uiImage?.size.height == 346)
    }
}
