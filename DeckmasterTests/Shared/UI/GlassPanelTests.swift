import SwiftUI
import Testing
import UIKit
@testable import Deckmaster

/// Glass draws a lit rim over its own content, which mustn't cross what stands
/// proud of a plate, such as a trainer's avatar or a binder's cover.
struct GlassPanelTests {
    @Test func aPlatesRimRunsBehindWhatStandsProudOfIt() throws {
        let screen = try HostedView(proud.glassPlate(overhang: 60))

        #expect(try screen.color(at: CGPoint(x: 66, y: 60)) == screen.color(at: CGPoint(x: 66, y: 80)))
    }

    /// A `GlassEffectContainer` draws glass over all that isn't on it.
    @Test func aPagesHeaderStaysOutOfItsSectionsContainer() throws {
        let screen = try HostedView(GlassPage {
            proud.glassPlate(overhang: 60)
        } content: {
            GlassSection { Text(verbatim: "1") }
        })

        #expect(try screen.color(at: CGPoint(x: 100, y: 76)) == screen.color(at: CGPoint(x: 100, y: 96)))
    }

    @Test func contentPanelRespectsTransparencySettings() throws {
        let panel = Color.clear.frame(width: 100, height: 100)
            .contentPanel(.tileRect)
            .environment(\.colorScheme, .light)
        let point = CGPoint(x: 50, y: 50)
        let screen = try HostedView(panel.background(.black))
        let overBlack = try screen.color(at: point)
        screen.show(panel.background(.white))
        let overWhite = try screen.color(at: point)
        #expect(overBlack[0] > 128)
        if UIAccessibility.isReduceTransparencyEnabled || UIAccessibility.isDarkerSystemColorsEnabled {
            #expect(overWhite == overBlack)
        } else {
            #expect(overWhite[0] > overBlack[0])
        }
    }

    @Test(arguments: AppTheme.allCases)
    func artworkKeepsTheSelectedPrint(theme: AppTheme) throws {
        let screen = try HostedView(PatternProbe(expected: theme.pattern).themePalette(.classic).appTheme(theme))
        #expect(try screen.color(at: CGPoint(x: 50, y: 50)) == [255, 255, 255])
    }

    private struct PatternProbe: View {
        let expected: ThemePattern
        @Environment(\.backdropPattern) private var pattern
        @Environment(\.appTheme) private var theme

        var body: some View {
            theme == .classic && pattern == expected ? Color.white : Color.black
        }
    }

    private var proud: some View {
        Color.red.frame(width: 100, height: 100)
    }
}
