import SwiftUI

/// Three cards fanned, the middle one holo. It sways on its own and tilts
/// under a finger, so the foil catches the light.
struct OnboardingHeroFan: View {
    private enum Constants {
        static let cardWidth: CGFloat = 150
        static let sideOffset: CGFloat = 78
        static let sideDrop: CGFloat = 18
        static let sideAngle: Double = 13
        static let sideScale: CGFloat = 0.9
        static let swayAmount: Double = 0.22
        static let swayPeriod: Double = 5
        static let shadowOpacity = 0.25
        static let shadowRadius: CGFloat = 18
        static let shadowY: CGFloat = 12
        static let frameHeightFactor: CGFloat = 1.25
    }

    /// Off-screen pages stop swaying.
    let isActive: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var dragTilt: CGSize?

    var body: some View {
        let cards = OnboardingTourSamples.heroCards
        let cardHeight = Constants.cardWidth / CardImageView.Constants.aspectRatio
        TimelineView(.animation(paused: !isActive || reduceMotion || dragTilt != nil)) { context in
            ZStack {
                sideCard(cards[0], angle: -Constants.sideAngle, x: -Constants.sideOffset)
                sideCard(cards[2], angle: Constants.sideAngle, x: Constants.sideOffset)
                CardImageView(imageBaseURL: cards[1], quality: .high)
                    .frame(width: Constants.cardWidth)
                    .modifier(CardSurfaceModifier(
                        variant: .holo,
                        cornerRadius: CardImageView.Constants.largeCornerRadius,
                        tilt: dragTilt ?? sway(at: context.date)
                    ))
                    .shadow(color: .black.opacity(Constants.shadowOpacity), radius: Constants.shadowRadius, y: Constants.shadowY)
            }
        }
        .frame(height: cardHeight * Constants.frameHeightFactor)
        .contentShape(.rect)
        .gesture(
            DragGesture(minimumDistance: .zero)
                .onChanged { value in
                    dragTilt = CardTilt.drag(value.translation, in: CGSize(width: Constants.cardWidth, height: cardHeight))
                }
                .onEnded { _ in
                    withAnimation(reduceMotion ? nil : Motion.pop) { dragTilt = nil }
                }
        )
        .accessibilityHidden(true)
    }

    private func sideCard(_ url: URL?, angle: Double, x: CGFloat) -> some View {
        CardImageView(imageBaseURL: url, quality: .high)
            .frame(width: Constants.cardWidth)
            .scaleEffect(Constants.sideScale)
            .rotationEffect(.degrees(angle), anchor: .bottom)
            .offset(x: x, y: Constants.sideDrop)
            .shadow(color: .black.opacity(Constants.shadowOpacity / 2), radius: Constants.shadowRadius / 2, y: Constants.shadowY / 2)
    }

    /// A slow figure of eight, so the shine moves across the card.
    private func sway(at date: Date) -> CGSize {
        guard isActive, !reduceMotion else { return .zero }
        let phase = date.timeIntervalSinceReferenceDate / Constants.swayPeriod * 2 * .pi
        return CGSize(width: sin(phase) * Constants.swayAmount, height: sin(phase * 2) * Constants.swayAmount / 2)
    }
}
