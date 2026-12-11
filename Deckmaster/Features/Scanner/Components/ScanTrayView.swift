// The scanner needs a camera and VisionKit's data scanner: iPhone and iPad only.
#if os(iOS)
import SwiftUI

/// The bottom tray: the recognised card, any error, and what this session added.
struct ScanTrayView: View {
    private enum Constants {
        static let spacing: CGFloat = 16
        static let padding: CGFloat = 16
        static let cornerRadius: CGFloat = 28
        static let bottomPadding: CGFloat = 8
        static let reviewSymbol = "chevron.forward"
        static let errorSymbol = "exclamationmark.triangle"
        static let animation = Animation.easeOut(duration: 0.2)
        static let entranceOffset: CGFloat = 16
    }

    @Bindable var viewModel: ScannerViewModel
    let onReview: () -> Void

    var body: some View {
        VStack(spacing: .zero) {
            if isVisible {
                tray
                    .transition(.opacity.combined(with: .offset(y: Constants.entranceOffset)))
            }
        }
        .animation(Constants.animation, value: isVisible)
        .animation(Constants.animation, value: matchedCardID)
        .animation(Constants.animation, value: viewModel.session.isEmpty)
    }

    private var tray: some View {
        // Anything that comes and goes sits above the card: the tray grows upwards,
        // so the Add button stays under the thumb.
        VStack(alignment: .leading, spacing: Constants.spacing) {
            if !viewModel.session.isEmpty {
                Button(action: onReview) {
                    HStack {
                        Text(.scannerReviewSessionButton(viewModel.addedCount))
                            .monospacedDigit()
                            .contentTransition(.numericText(value: Double(viewModel.addedCount)))
                        Spacer()
                        Text(.scannerReviewButton)
                            .foregroundStyle(.secondary)
                        Image(systemName: Constants.reviewSymbol)
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(.tertiary)
                    }
                    .contentShape(.rect)
                }
                .buttonStyle(.plain)
                if matchedCardID != nil { Divider() }
            }
            if let error = viewModel.actionError {
                Label {
                    Text(error)
                } icon: {
                    Image(systemName: Constants.errorSymbol).symbolVariant(.fill).symbolTone(.danger)
                }
                .font(.footnote)
                .foregroundStyle(.red)
            }
            if case .matched(let match) = viewModel.status {
                ScanMatchView(
                    cardID: match.card.cardID,
                    selectedVariant: $viewModel.selectedVariant,
                    showsVariants: viewModel.addsCopies,
                    isAlreadyAdded: !viewModel.canAdd(match.card.cardID)
                ) {
                    viewModel.addCurrentCard()
                }
                .id(match.card.cardID)
                .transition(.opacity)
            }
        }
        .padding(Constants.padding)
        .background(.regularMaterial, in: .rect(cornerRadius: Constants.cornerRadius))
        .padding(.horizontal)
        .padding(.bottom, Constants.bottomPadding)
    }

    private var isVisible: Bool {
        matchedCardID != nil || !viewModel.session.isEmpty || viewModel.actionError != nil
    }

    private var matchedCardID: String? {
        if case .matched(let match) = viewModel.status { match.card.cardID } else { nil }
    }
}
#endif
