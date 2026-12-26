#if os(iOS)
import SwiftUI

/// The camera stays in place when the result changes or the tray grows.
struct ScannerView: View {
    @State private var viewModel: ScannerViewModel
    @State private var isShowingReview = false
    @State private var guideFrame = CGRect.zero
    @Environment(ReviewPromptManager.self) private var reviewPrompt: ReviewPromptManager?
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize

    init(viewModel: ScannerViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        NavigationStack {
            Group {
                switch viewModel.isCameraAllowed {
                case true?:
                    DataScannerView(isPaused: isShowingReview, guideFrame: guideFrame) { lines in
                        if !isShowingReview { viewModel.recognized(lines) }
                    }
                    .ignoresSafeArea(edges: .bottom)
                    .accessibilityHidden(true)
                    .overlay { controls }
                case false?:
                    CameraAccessDeniedView()
                case nil:
                    ProgressView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .themeBackdrop(.quiet)
            .navigationTitle(.scannerRootTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(.commonDoneButton) {
                        if viewModel.addedCount > 0, viewModel.actionError == nil {
                            reviewPrompt?.completedTask()
                        }
                        dismiss()
                    }
                }
            }
            .sheet(isPresented: $isShowingReview) {
                ScanSessionReviewView(viewModel: viewModel)
            }
        }
        .sensoryFeedback(.success, trigger: viewModel.addedCount) { old, new in new > old }
        .onChange(of: viewModel.status) { _, status in
            if case .matched(let match) = status {
                AccessibilityNotification.Announcement(match.card.name).post()
            }
        }
        .task { await viewModel.checkCameraAccess() }
        .onDisappear { viewModel.stop() }
    }

    /// Keep a clear target even with the largest text sizes. In landscape
    /// the controls sit to the side, leaving the full height for the camera.
    private var controls: some View {
        GeometryReader { proxy in
            let wide = proxy.size.width > proxy.size.height
            let guideFraction: CGFloat = typeSize.isAccessibilitySize ? 0.48 : 0.40
            let layout = wide ? AnyLayout(HStackLayout(spacing: 0)) : AnyLayout(VStackLayout(spacing: 0))
            layout {
                ScanStatusView(status: viewModel.status, isCardInView: viewModel.isCardInView, guideFrame: $guideFrame)
                    .frame(height: wide ? nil : proxy.size.height * guideFraction)
                ScanTrayView(viewModel: viewModel) {
                    viewModel.stop()
                    isShowingReview = true
                }
                .padding(12)
                .frame(maxWidth: wide ? min(420, proxy.size.width * 0.5) : .infinity,
                       maxHeight: .infinity, alignment: wide ? .center : .bottom)
            }
        }
    }
}
#endif
