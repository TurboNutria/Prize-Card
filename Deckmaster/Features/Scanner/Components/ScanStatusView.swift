#if os(iOS)
import SwiftUI

/// The contrasting keyline keeps the theme's corners visible on light and dark cards.
struct ScanStatusView: View {
    private enum Constants {
        static let stripAspectRatio: CGFloat = 5
        static let maxWidth: CGFloat = 340
        static let cornerLength: CGFloat = 22
        static let cornerRadius: CGFloat = 10
    }

    let status: ScannerViewModel.Status
    let isCardInView: Bool
    @Binding var guideFrame: CGRect
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(spacing: 16) {
            let frame = ScanStripBrackets(cornerLength: Constants.cornerLength, cornerRadius: Constants.cornerRadius)
            frame.stroke(.themeOnAccent, style: StrokeStyle(lineWidth: 7, lineCap: .round))
                .overlay {
                    frame.stroke(isCardInView ? .themeHighlight : .themeFill,
                                 style: StrokeStyle(lineWidth: 4, lineCap: .round))
                }
                .shadow(color: .black.opacity(0.55), radius: 3, y: 1)
                .aspectRatio(Constants.stripAspectRatio, contentMode: .fit)
                .frame(maxWidth: Constants.maxWidth)
                .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { guideFrame = $0 }
                .accessibilityHidden(true)
            Label {
                Text(hint)
            } icon: {
                Image(systemName: isCardInView ? "checkmark.circle.fill" : "viewfinder")
                    .foregroundStyle(.themeHighlight)
            }
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(.themeInk)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background {
                RoundedRectangle(cornerRadius: 22)
                    .fill(.themeSurface)
                    .shadow(color: .black.opacity(0.15), radius: 6, y: 2)
            }
            .tintedBorder(.rect(cornerRadius: 22))
            .contentTransition(.opacity)
        }
        .padding(.horizontal, 24)
        .padding(.top, typeSize.isAccessibilitySize ? 0 : 72)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .animation(reduceMotion ? nil : .easeOut(duration: 0.2), value: hint)
        .allowsHitTesting(false)
    }

    private var hint: LocalizedStringResource {
        switch status {
        case .lookingForCard: .scannerLookingForCardLabel
        case .readingCard: .scannerReadingCardLabel
        case .matched: isCardInView ? .scannerFoundLabel : .scannerNextLabel
        }
    }
}
#endif
