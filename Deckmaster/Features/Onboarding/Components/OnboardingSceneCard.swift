import SwiftUI

/// The raised surface a tour page's scene sits on.
struct OnboardingSceneCard<Content: View>: View {
    /// Computed: a generic type can't store statics.
    private enum Constants {
        static var cornerRadius: CGFloat { 26 }
        static var padding: CGFloat { 16 }
        static var shadowOpacity: Double { 0.08 }
        static var shadowRadius: CGFloat { 20 }
        static var shadowY: CGFloat { 10 }
    }

    @ViewBuilder let content: Content

    var body: some View {
        content
            .padding(Constants.padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.themeSurface, in: .rect(cornerRadius: Constants.cornerRadius, style: .continuous))
            .shadow(color: .black.opacity(Constants.shadowOpacity), radius: Constants.shadowRadius, y: Constants.shadowY)
            // A picture of the app, not the app: VoiceOver reads the page's text instead.
            .accessibilityHidden(true)
            .allowsHitTesting(false)
    }
}
