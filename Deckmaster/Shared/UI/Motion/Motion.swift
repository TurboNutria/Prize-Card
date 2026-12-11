import SwiftUI

/// The app's timing, so every count, card and page moves alike.
enum Motion {
    /// A number rolling to its new value.
    static let number = Animation.snappy(duration: 0.3)
    /// Cells and rows making room when one comes or goes.
    static let layout = Animation.smooth(duration: 0.35)
    /// A chart or a bar building up the first time it's seen.
    static let reveal = Animation.smooth(duration: 0.8)
    /// A choice confirmed: a check popping in, a card pressing down.
    static let pop = Animation.spring(duration: 0.3, bounce: 0.4)
}
