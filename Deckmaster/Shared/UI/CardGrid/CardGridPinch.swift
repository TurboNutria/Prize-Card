import SwiftUI

/// Only the preview observes the scale while the fingers move.
@Observable
final class CardGridPinch {
    var scale: CGFloat = 1
    private(set) var isSettling = false

    /// Return the preview to its natural size and reflow the grid together.
    /// On cancellation only the preview changes.
    func settle(reduceMotion: Bool, resize: () -> Void = {}) {
        isSettling = !reduceMotion
        withAnimation(reduceMotion ? nil : Motion.layout, completionCriteria: .removed) {
            scale = 1
            resize()
        } completion: {
            self.isSettling = false
        }
    }
}
