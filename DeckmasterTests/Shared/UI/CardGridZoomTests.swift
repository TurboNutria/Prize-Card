import CoreGraphics
import Testing
@testable import Deckmaster

struct CardGridZoomTests {
    @MainActor
    @Test func thePreviewResetsInTheSameUpdateAsTheGrid() {
        let pinch = CardGridPinch()
        pinch.scale = 1.4
        var scaleDuringResize: CGFloat?
        pinch.settle(reduceMotion: false) {
            scaleDuringResize = pinch.scale
        }
        #expect(scaleDuringResize == 1)

        pinch.scale = 0.8
        pinch.settle(reduceMotion: true)
        #expect(pinch.scale == 1)
    }

    @Test func previewTracksTheFingersBetweenStops() {
        let start = CardGridZoom.medium
        for scale: CGFloat in [0.7, 0.95, 1, 1.05, 1.1, 1.2, 1.7] {
            #expect(start.previewScale(for: scale) == scale)
        }
        #expect(start.nearest(to: 1.05) == start)
        #expect(start.nearest(to: 1.2) == .large)
        #expect(start.nearest(to: 0.85) == .small)
    }

    @Test func aSinglePinchCanReachEveryPresetFromEveryOtherPreset() {
        for start in CardGridZoom.allCases {
            for target in CardGridZoom.allCases {
                let scale = target.cellWidth / start.cellWidth
                #expect(start.nearest(to: scale) == target)
                #expect(start.previewScale(for: scale) == scale)
            }
        }
    }

    @Test func previewResistsOverzoomAndReleaseStaysInRange() {
        let smallest = CardGridZoom.smallest
        let largest = CardGridZoom.largest
        #expect((0.9..<1).contains(smallest.previewScale(for: -1)))
        #expect((1...1.1).contains(largest.previewScale(for: 10)))
        #expect(largest.nearest(to: 0) == smallest)
        #expect(smallest.nearest(to: 10) == largest)
        for invalid: CGFloat in [.infinity, -.infinity, .nan] {
            #expect(CardGridZoom.large.previewScale(for: invalid) == 1)
            #expect(CardGridZoom.large.nearest(to: invalid) == .large)
        }
    }
}
