import SwiftUI

/// One tour page: a scene from the app, the tab it lives in, a title and a
/// few lines. Side by side on wide windows, stacked on narrow ones.
struct OnboardingTourPage<Scene: View>: View {
    /// Computed: a generic type can't store statics.
    private enum Constants {
        static var spacing: CGFloat { 24 }
        static var wideSpacing: CGFloat { 32 }
        static var wideSceneWidth: CGFloat { 320 }
        static var textSpacing: CGFloat { 10 }
        static var lineSpacing: CGFloat { 8 }
    }

    let section: AppSection
    let title: LocalizedStringResource
    let lines: [LocalizedStringResource]
    var note: OnboardingDeviceNote?
    let isWide: Bool
    @ViewBuilder let scene: Scene

    var body: some View {
        if isWide {
            HStack(alignment: .center, spacing: Constants.wideSpacing) {
                scene.frame(width: Constants.wideSceneWidth)
                text
            }
            .frame(maxHeight: .infinity)
        } else {
            ScrollView {
                VStack(alignment: .leading, spacing: Constants.spacing) {
                    scene
                    text
                }
                .padding(.horizontal)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
    }

    private var text: some View {
        VStack(alignment: .leading, spacing: Constants.textSpacing) {
            Label {
                Text(section.title)
            } icon: {
                section.navigationImage(selected: true)
            }
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(.themeInk)
            Text(title)
                .font(.screenTitle)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            VStack(alignment: .leading, spacing: Constants.lineSpacing) {
                ForEach(lines.indices, id: \.self) { index in
                    Text(lines[index])
                }
                if let note {
                    OnboardingDeviceNoteView(note: note)
                }
            }
            .foregroundStyle(.themeSecondaryText)
            .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
