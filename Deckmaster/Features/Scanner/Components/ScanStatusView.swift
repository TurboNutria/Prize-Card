// The scanner needs a camera and VisionKit's data scanner: iPhone and iPad only.
#if os(iOS)
import SwiftUI

/// Where to hold the card's bottom strip ("G SVI ES 003/198"), and what the
/// scanner is doing. The corners firm up and close in once a card is recognised.
struct ScanStatusView: View {
    private enum Constants {
        /// The printed strip is a long, low band across the card's foot.
        static let stripAspectRatio: CGFloat = 5
        static let maxWidth: CGFloat = 320
        static let horizontalMargin: CGFloat = 48
        static let spacing: CGFloat = 16
        static let cornerLength: CGFloat = 20
        static let cornerRadius: CGFloat = 8
        static let lineWidth: CGFloat = 3
        static let lensPadding: CGFloat = 4
        static let lensSampleOffset = CGSize(width: 3, height: 3)
        /// White reads over any camera image, where the theme's tint may not.
        static let idleOpacity: CGFloat = 0.6
        static let matchedScale: CGFloat = 0.96
        static let hintHorizontalPadding: CGFloat = 16
        static let hintVerticalPadding: CGFloat = 8
        static let animation = Animation.easeOut(duration: 0.2)
    }

    let status: ScannerViewModel.Status

    var body: some View {
        VStack(spacing: Constants.spacing) {
            brackets
                .foregroundStyle(.white.opacity(isMatched ? 1 : Constants.idleOpacity))
                .aspectRatio(Constants.stripAspectRatio, contentMode: .fit)
                .frame(maxWidth: Constants.maxWidth)
                .background {
                    brackets
                        .foregroundStyle(.cyan.opacity(isMatched ? 0.5 : 0.32))
                        .padding(Constants.lensPadding)
                        .distortionEffect(ShaderLibrary.scanGuideLens(.boundingRect), maxSampleOffset: Constants.lensSampleOffset)
                        .padding(-Constants.lensPadding)
                }
                .scaleEffect(isMatched ? Constants.matchedScale : 1)
                .accessibilityHidden(true)
            Text(hint)
                .font(.subheadline.weight(.medium))
                .multilineTextAlignment(.center)
                .padding(.horizontal, Constants.hintHorizontalPadding)
                .padding(.vertical, Constants.hintVerticalPadding)
                .background(.regularMaterial, in: .capsule)
                .opacity(isMatched ? .zero : 1)
                .contentTransition(.opacity)
        }
        .padding(.horizontal, Constants.horizontalMargin)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .animation(Constants.animation, value: status)
        .allowsHitTesting(false)
    }

    private var brackets: some View {
        ScanStripBrackets(cornerLength: Constants.cornerLength, cornerRadius: Constants.cornerRadius)
            .stroke(style: StrokeStyle(lineWidth: Constants.lineWidth, lineCap: .round))
    }

    private var isMatched: Bool {
        if case .matched = status { true } else { false }
    }

    private var hint: LocalizedStringResource {
        switch status {
        case .readingCard: .scannerReadingCardLabel
        case .lookingForCard, .matched: .scannerLookingForCardLabel
        }
    }
}
#endif
