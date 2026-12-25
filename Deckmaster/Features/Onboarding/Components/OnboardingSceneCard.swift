import SwiftUI

/// The pane of glass a tour page's scene sits on.
struct OnboardingSceneCard<Content: View>: View {
    /// Computed: a generic type can't store statics.
    private enum Constants {
        static var cornerRadius: CGFloat { 26 }
        static var padding: CGFloat { 16 }
    }

    @ViewBuilder let content: Content

    var body: some View {
        content
            .padding(Constants.padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .glassPanel(.rect(cornerRadius: Constants.cornerRadius, style: .continuous))
            // A picture of the app, not the app: VoiceOver reads the page's text instead.
            .accessibilityHidden(true)
            .allowsHitTesting(false)
    }
}
