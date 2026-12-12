import SwiftUI

/// The app's display voice: SF Expanded, for the titles and scores that give
/// a screen its identity. Body text, rows and subtitles keep the default width.
extension Font {
    static func display(_ style: Font.TextStyle, weight: Font.Weight = .bold) -> Font {
        .system(style, weight: weight).width(.expanded)
    }

    static var screenTitle: Font { .display(.largeTitle) }
    static var sectionTitle: Font { .display(.title3, weight: .semibold) }
    static var objectTitle: Font { .display(.headline, weight: .semibold) }
    static var collectorMetadata: Font { .caption.monospaced() }
    static var record: Font { .display(.title, weight: .heavy) }
}
