import SwiftData
import SwiftUI

/// First launch: a welcome, three tour pages while the card index downloads,
/// the trainer's name, then a first thing to do. It can't be swiped away.
/// Narrow windows fill the screen; wide ones show the same pages on a card.
struct OnboardingView: View {
    private enum Constants {
        static let wideWidth: CGFloat = 720
        static let wideHeight: CGFloat = 640
        static let wideCornerRadius: CGFloat = 34
        static let widePadding: CGFloat = 28
        static let spacing: CGFloat = 16
        static let actionSpacing: CGFloat = 8
        static let shadowOpacity = 0.18
        static let shadowRadius: CGFloat = 40
        static let shadowY: CGFloat = 20
    }

    @State private var viewModel: OnboardingViewModel
    private let onFinish: (OnboardingViewModel.FirstStep?) -> Void

    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.hingePosture) private var hingePosture
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// Watched so a profile iCloud brings while onboarding is open shows up.
    @Query(sort: \TrainerProfile.createdAt) private var profiles: [TrainerProfile]
    /// The newest set in the index, for "Browse sets".
    @Query private var latestSets: [CatalogSet]

    /// `onFinish` gets what the trainer chose to do first, or nil when they
    /// came back from iCloud and went straight in.
    init(viewModel: OnboardingViewModel, onFinish: @escaping (OnboardingViewModel.FirstStep?) -> Void) {
        _viewModel = State(initialValue: viewModel)
        self.onFinish = onFinish
        var latest = FetchDescriptor<CatalogSet>(
            predicate: #Predicate { $0.isIndexed },
            sortBy: [SortDescriptor(\.releaseDate, order: .reverse)]
        )
        latest.fetchLimit = 1
        _latestSets = Query(latest)
    }

    var body: some View {
        content
            .interactiveDismissDisabled()
            .scrollDismissesKeyboard(.immediately)
            .onChange(of: profiles.first?.persistentModelID, initial: true) {
                if let profile = profiles.first {
                    viewModel.showSavedProfile(name: profile.name, avatar: profile.avatar, playerID: profile.playerID)
                }
            }
            .onAppear { viewModel.startDownloadIfNeeded() }
            .onDisappear { viewModel.stopDownload() }
    }

    @ViewBuilder
    private var content: some View {
        #if os(macOS)
        flow
            .padding(Constants.widePadding)
            .frame(width: Constants.wideWidth, height: Constants.wideHeight)
            .background(.themeGroupedBackground)
        #else
        if isWide {
            flow
                .padding(Constants.widePadding)
                .frame(maxWidth: Constants.wideWidth, maxHeight: Constants.wideHeight)
                .background(.themeGroupedBackground, in: .rect(cornerRadius: Constants.wideCornerRadius, style: .continuous))
                .shadow(color: .black.opacity(Constants.shadowOpacity), radius: Constants.shadowRadius, y: Constants.shadowY)
                .padding()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(.themeBackground)
        } else {
            flow
                .padding(.vertical)
                .background(.themeGroupedBackground)
        }
        #endif
    }

    @ViewBuilder
    private var flow: some View {
        if viewModel.showsWelcomeBack {
            welcomeBack
        } else if viewModel.step == .firstStep {
            firstStep
        } else {
            tour
        }
    }

    // MARK: Pages

    private var tour: some View {
        VStack(spacing: Constants.spacing) {
            OnboardingTopBar(
                showsBack: viewModel.step != .welcome,
                showsSkip: viewModel.step.isTour,
                onBack: { animate { viewModel.goBack() } },
                onSkip: { animate { viewModel.skipTour() } }
            )
            .padding(.horizontal, barPadding)
            pages
            OnboardingFooter(
                step: viewModel.step,
                downloadState: viewModel.downloadState,
                buttonTitle: viewModel.step == .welcome ? .onboardingGetStartedButton : .onboardingContinueButton,
                isEnabled: viewModel.step != .trainer || viewModel.canStart,
                isWide: isWide,
                onRetry: viewModel.startDownload,
                onContinue: continueTapped
            )
            .padding(.horizontal, barPadding)
        }
        .transition(.opacity)
    }

    @ViewBuilder
    private var pages: some View {
        #if os(iOS)
        TabView(selection: stepSelection) {
            ForEach(OnboardingViewModel.Step.dotted, id: \.self) { step in
                page(for: step).tag(step)
            }
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
        #else
        page(for: viewModel.step)
            .id(viewModel.step)
            .transition(.opacity)
        #endif
    }

    @ViewBuilder
    private func page(for step: OnboardingViewModel.Step) -> some View {
        switch step {
        case .welcome:
            OnboardingWelcomePage(isActive: viewModel.step == .welcome)
        case .collection:
            OnboardingTourPage(
                section: .collection,
                title: .onboardingCollectionTitle,
                lines: [.onboardingCollectionSetsLine, .onboardingCollectionPrintingsLine, .onboardingCollectionAddLine],
                isWide: isWide
            ) {
                OnboardingCollectionScene()
            }
        case .decks:
            OnboardingTourPage(
                section: .decks,
                title: .onboardingDecksTitle,
                lines: [
                    .onboardingDecksPasteLine,
                    .onboardingDecksMissingLine,
                    viewModel.explainsSuggestions ? .onboardingDecksIntelligenceLine : .onboardingDecksSuggestionsLine,
                ],
                isWide: isWide
            ) {
                OnboardingDecksScene(explainsSuggestions: viewModel.explainsSuggestions)
            }
        case .play:
            OnboardingTourPage(
                section: .play,
                title: .onboardingPlayTitle,
                lines: [.onboardingPlayLogLine, .onboardingPlayStatsLine],
                note: deviceNote,
                isWide: isWide
            ) {
                OnboardingPlayScene()
            }
        case .trainer:
            OnboardingTrainerPage(viewModel: viewModel)
        case .firstStep:
            EmptyView()
        }
    }

    private var firstStep: some View {
        VStack(spacing: Constants.spacing) {
            OnboardingFirstStepPage(
                trainerName: viewModel.trimmedName,
                isCatalogReady: viewModel.isDownloadReady,
                canScan: canScan,
                onChoose: choose
            )
            Button { choose(.explore) } label: {
                Text(.onboardingFirstStepExploreButton)
                    .font(.headline)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.glass)
            .controlSize(.extraLarge)
            .padding(.horizontal, barPadding)
        }
        .transition(.opacity)
    }

    private var welcomeBack: some View {
        VStack(spacing: Constants.spacing) {
            OnboardingWelcomeBackPage(
                name: viewModel.trimmedName,
                avatar: viewModel.avatar,
                downloadState: viewModel.downloadState,
                onRetry: viewModel.startDownload
            )
            VStack(spacing: Constants.actionSpacing) {
                if let saveError = viewModel.saveError {
                    Text(saveError)
                        .font(.footnote)
                        .foregroundStyle(.red)
                }
                Button {
                    if viewModel.finish() { onFinish(nil) }
                } label: {
                    Text(.onboardingContinueButton)
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                }
                .controlSize(.extraLarge)
                .themedProminentButtonStyle()
                .keyboardShortcut(.defaultAction)
                Button(.onboardingWelcomeBackTourButton) {
                    animate { viewModel.showTourAnyway() }
                }
                .buttonStyle(.borderless)
                .controlSize(.large)
            }
            .padding(.horizontal, barPadding)
        }
        .transition(.opacity)
    }

    // MARK: Helpers

    private var isWide: Bool {
        #if os(macOS)
        true
        #else
        horizontalSizeClass == .regular
        #endif
    }

    /// The bars line up with the pages' own margins on narrow windows.
    private var barPadding: CGFloat {
        isWide ? .zero : Constants.spacing
    }

    private var canScan: Bool {
        #if os(iOS)
        DataScannerView.isSupported
        #else
        false
        #endif
    }

    private var deviceNote: OnboardingDeviceNote? {
        #if os(macOS)
        .menuBar
        #else
        hingePosture == .none ? nil : .tableMode
        #endif
    }

    private var stepSelection: Binding<OnboardingViewModel.Step> {
        Binding { viewModel.step } set: { viewModel.show($0) }
    }

    private func continueTapped() {
        animate {
            if viewModel.step == .trainer {
                viewModel.saveAndContinue()
            } else {
                viewModel.advance()
            }
        }
    }

    /// The page asks for sets without one: the newest is only known here, once the index has it.
    private func choose(_ choice: OnboardingViewModel.FirstStep) {
        switch choice {
        case .browseSets:
            onFinish(.browseSets(latestSetID: latestSets.first?.setID))
        default:
            onFinish(choice)
        }
    }

    private func animate(_ change: () -> Void) {
        withAnimation(reduceMotion ? nil : Motion.layout, change)
    }
}
