import SwiftUI

/// The app's timing, so every count, card and page moves alike.
enum Motion {
    /// A number rolling to its new value.
    static let number = Animation.snappy(duration: 0.3)
}
