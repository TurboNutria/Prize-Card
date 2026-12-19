#if os(iOS)
import SwiftUI

/// The same controls stay available before and after the first match.
struct ScanTrayView: View {
    @Bindable var viewModel: ScannerViewModel
    let onReview: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        ViewThatFits(in: .vertical) {
            contents.fixedSize(horizontal: false, vertical: true)
            ScrollView { contents }
                .scrollBounceBehavior(.basedOnSize)
                .clipShape(.rect(cornerRadius: 28))
        }
        .frame(maxWidth: 480)
        .background {
            RoundedRectangle(cornerRadius: 28)
                .fill(.themeSurface)
                .shadow(color: .black.opacity(0.18), radius: 12, y: 4)
        }
        .tintedBorder(.rect(cornerRadius: 28))
    }

    private var contents: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Grow upwards so the Add button and auto-add switch stay put.
            if !viewModel.session.isEmpty {
                Button(action: onReview) {
                    let layout = typeSize.isAccessibilitySize
                        ? AnyLayout(VStackLayout(alignment: .leading))
                        : AnyLayout(HStackLayout())
                    layout {
                        Text(.scannerReviewSessionButton(viewModel.addedCount))
                            .monospacedDigit()
                        if !typeSize.isAccessibilitySize { Spacer() }
                        HStack {
                            Text(.scannerReviewButton)
                            Image(systemName: "chevron.forward").font(.footnote.bold())
                        }
                    }
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.themeAccent)
                    .padding(.horizontal, 12)
                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                    .background(.themeGroupedBackground, in: .rect(cornerRadius: 14))
                    .contentShape(.rect)
                }
                .buttonStyle(.plain)
            }
            if let error = viewModel.actionError {
                Label {
                    Text(error)
                } icon: {
                    Image(systemName: "exclamationmark.triangle.fill").symbolTone(.danger)
                }
                .font(.subheadline)
            }
            if case .matched(let match) = viewModel.status {
                ScanMatchView(card: match.card, viewModel: viewModel)
                    .id(match.card.cardID)
            } else {
                ScanInstructionsView()
            }
            Divider()
            Toggle(isOn: $viewModel.isContinuous) {
                Label {
                    Text(.scannerContinuousToggle)
                } icon: {
                    Image(systemName: "bolt.fill").foregroundStyle(.themeAccent)
                }
            }
            .toggleStyle(.switch)
            .tint(ThemeColor.themeFill)
            .frame(minHeight: 44)
        }
        .foregroundStyle(.themeText)
        .padding(16)
    }
}
#endif
