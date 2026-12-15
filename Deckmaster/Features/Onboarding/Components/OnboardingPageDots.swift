import SwiftUI

struct OnboardingPageDots: View {
    private enum Constants {
        static let spacing: CGFloat = 8
        static let side: CGFloat = 7
        static let currentWidth: CGFloat = 18
    }

    let current: OnboardingViewModel.Step

    var body: some View {
        let steps = OnboardingViewModel.Step.dotted
        HStack(spacing: Constants.spacing) {
            ForEach(steps, id: \.self) { step in
                Capsule()
                    .fill(step == current ? AnyShapeStyle(.themeAccent) : AnyShapeStyle(.fill.secondary))
                    .frame(width: step == current ? Constants.currentWidth : Constants.side, height: Constants.side)
            }
        }
        .animation(Motion.layout, value: current)
        .accessibilityElement()
        .accessibilityLabel(Text(.onboardingPageLabel((steps.firstIndex(of: current) ?? .zero) + 1, steps.count)))
    }
}
