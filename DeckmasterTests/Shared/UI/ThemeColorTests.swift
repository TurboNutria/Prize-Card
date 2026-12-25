import SwiftUI
import Testing
@testable import Deckmaster

struct ThemeColorTests {
    /// The sidebar's selected row is the hardest place it's written: these are
    /// its colours over the frosted backdrop, measured on an iPad.
    @Test(arguments: [
        (AppTheme.classic, 0x98C9F3, 0x124B8E),
        (.pastelPink, 0xE9B7D0, 0x6F4458),
        (.pastelBlue, 0xA2CDE8, 0x2B5970),
        (.pokedex, 0xF0AAAE, 0x812632),
        (.green, 0xAFCAAF, 0x455309),
    ] as [(AppTheme, UInt32, UInt32)])
    func highlightedTextReadsOnASelectedSidebarRow(theme: AppTheme, light: UInt32, dark: UInt32) {
        for (scheme, row) in [(ColorScheme.light, light), (.dark, dark)] {
            var environment = EnvironmentValues()
            environment.appTheme = theme
            environment.colorScheme = scheme
            let ink = ThemeColor.themeHighlightInk.resolve(in: environment).resolve(in: environment)
            let text = OKLab(red: Double(ink.red), green: Double(ink.green), blue: Double(ink.blue))
            #expect(text.contrast(with: OKLab(PlatformColor(hex: row))) >= 4.5, "\(scheme)")
        }
    }
}
