import Foundation
import Observation

/// First launch: a short tour of the app while the card index downloads,
/// then the trainer's name and a first thing to do.
@Observable
final class OnboardingViewModel {
    /// The pages, in order.
    enum Step: Int, CaseIterable, Comparable {
        case welcome
        case collection
        case decks
        case play
        case trainer
        case firstStep

        static func < (lhs: Step, rhs: Step) -> Bool {
            lhs.rawValue < rhs.rawValue
        }

        /// The pages that can be skipped to the trainer's name.
        var isTour: Bool {
            self < .trainer
        }

        /// Pages with a dot: all but the first step, which comes after the save.
        static let dotted: [Step] = [.welcome, .collection, .decks, .play, .trainer]
    }

    /// What the trainer picked to do first, done once onboarding closes.
    enum FirstStep: Hashable {
        case pasteDeck
        case scanCards
        /// Opens on the newest set when the index has one.
        case browseSets(latestSetID: String?)
        case explore
    }

    enum DownloadState: Equatable {
        case idle
        case downloading(fraction: Double)
        case ready
        case failed(LocalizedStringResource)

        static func == (lhs: DownloadState, rhs: DownloadState) -> Bool {
            switch (lhs, rhs) {
            case (.idle, .idle), (.ready, .ready): true
            case let (.downloading(left), .downloading(right)): left == right
            case let (.failed(left), .failed(right)): left.key == right.key
            default: false
            }
        }
    }

    var name = ""
    /// Optional; saved as digits only.
    var playerID = ""
    private(set) var avatar: TrainerAvatar = .none
    /// True once the form shows a profile that already exists, from this
    /// device or from iCloud. Start then saves edits into it.
    private(set) var isShowingSavedProfile = false
    private(set) var downloadState: DownloadState = .idle
    private(set) var isProcessingPhoto = false
    private(set) var saveError: LocalizedStringResource?
    private(set) var step: Step = .welcome
    /// Set once the trainer chose the tour over the "Welcome back" page.
    private(set) var wantsTourAnyway = false
    /// Apple Intelligence explains suggestions here. The Decks page says so only then.
    let explainsSuggestions: Bool

    private let downloadCatalog: DownloadCatalogUseCase
    private let saveProfile: SaveProfileUseCase
    private let createProfile: CreateProfileIfMissingUseCase
    private let firstCloudImport: FirstCloudImportUseCase
    private let prepareAvatarPhoto: PrepareAvatarPhotoUseCase
    private let savePlayerID: SavePlayerIDUseCase
    private var downloadTask: Task<Void, Never>?

    init(
        downloadCatalog: DownloadCatalogUseCase,
        saveProfile: SaveProfileUseCase,
        createProfile: CreateProfileIfMissingUseCase,
        firstCloudImport: FirstCloudImportUseCase,
        savePlayerID: SavePlayerIDUseCase,
        advisorAvailability: AdvisorAvailabilityUseCase? = nil,
        prepareAvatarPhoto: PrepareAvatarPhotoUseCase = PrepareAvatarPhotoUseCase()
    ) {
        self.explainsSuggestions = advisorAvailability?.execute().isAvailable == true
        self.savePlayerID = savePlayerID
        self.downloadCatalog = downloadCatalog
        self.saveProfile = saveProfile
        self.createProfile = createProfile
        self.firstCloudImport = firstCloudImport
        self.prepareAvatarPhoto = prepareAvatarPhoto
    }

    /// Onboarding downloads through the updater, so its run also counts as the last update.
    convenience init(dependencies: AppDependencies) {
        self.init(
            downloadCatalog: DownloadCatalogUseCase(indexer: dependencies.catalogUpdater),
            saveProfile: SaveProfileUseCase(profiles: dependencies.profiles),
            createProfile: CreateProfileIfMissingUseCase(profiles: dependencies.profiles),
            firstCloudImport: FirstCloudImportUseCase(monitor: dependencies.cloudImport),
            savePlayerID: SavePlayerIDUseCase(profiles: dependencies.profiles),
            advisorAvailability: AdvisorAvailabilityUseCase(advisor: dependencies.advisor)
        )
    }

    /// A profile from iCloud turned up during the tour: the trainer has been
    /// here before, so they're offered the way out.
    var showsWelcomeBack: Bool {
        isShowingSavedProfile && !wantsTourAnyway && step.isTour
    }

    var isDownloadReady: Bool {
        downloadState == .ready
    }

    /// A page swiped to. The first step only comes from saving.
    func show(_ next: Step) {
        guard next != .firstStep else { return }
        step = next
    }

    func advance() {
        guard let next = Step(rawValue: step.rawValue + 1) else { return }
        show(next)
    }

    func goBack() {
        guard step != .firstStep, let previous = Step(rawValue: step.rawValue - 1) else { return }
        show(previous)
    }

    func skipTour() {
        show(.trainer)
    }

    func showTourAnyway() {
        wantsTourAnyway = true
        show(.collection)
    }

    /// Saves the profile and moves on to the first step.
    func saveAndContinue() {
        if finish() { step = .firstStep }
    }

    /// While true, a profile made on another device may still arrive.
    var isCheckingICloud: Bool {
        !isShowingSavedProfile && firstCloudImport.isPending
    }

    var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// Cards come from the index, so picking one waits for the download.
    var canChooseCard: Bool {
        isDownloadReady
    }

    var canStart: Bool {
        !trimmedName.isEmpty
    }

    /// Starts the download unless one is running or done: the flow can
    /// appear again when the window changes size.
    func startDownloadIfNeeded() {
        switch downloadState {
        case .idle, .failed: startDownload()
        case .downloading, .ready: break
        }
    }

    func startDownload() {
        downloadTask?.cancel()
        downloadTask = Task { await download() }
    }

    func stopDownload() {
        downloadTask?.cancel()
        downloadTask = nil
    }

    func download() async {
        downloadState = .downloading(fraction: .zero)
        do {
            try await downloadCatalog.execute { @MainActor [weak self] progress in
                self?.downloadState = .downloading(fraction: progress.fraction)
            }
            downloadState = .ready
        } catch {
            downloadState = Task.isCancelled ? .idle : .failed(userMessage(for: error))
        }
    }

    /// Fills the form with a profile that exists already, unless the trainer
    /// has started on their own.
    func showSavedProfile(name: String, avatar: TrainerAvatar, playerID: String? = nil) {
        guard !isShowingSavedProfile, trimmedName.isEmpty, self.avatar == .none, self.playerID.isEmpty else { return }
        self.name = name
        self.avatar = avatar
        self.playerID = playerID ?? ""
        isShowingSavedProfile = true
    }

    func setPhoto(_ data: Data?) async {
        guard let data else {
            avatar = .none
            return
        }
        isProcessingPhoto = true
        if let prepared = await prepareAvatarPhoto.execute(data) {
            avatar = .photo(prepared)
        }
        isProcessingPhoto = false
    }

    func chooseCard(id: String) {
        avatar = .card(id: id)
    }

    /// Saves the profile. Returns whether onboarding is complete. A profile
    /// that arrived after the trainer started typing is kept, not overwritten,
    /// though a Player ID typed here is added to it.
    @discardableResult
    func finish() -> Bool {
        guard canStart else { return false }
        do {
            if isShowingSavedProfile {
                try saveProfile.execute(name: trimmedName, avatar: avatar)
            } else {
                try createProfile.execute(name: trimmedName, avatar: avatar)
            }
            if isShowingSavedProfile || PlayerIDFormat.normalized(playerID) != nil {
                try savePlayerID.execute(playerID)
            }
            saveError = nil
            return true
        } catch {
            saveError = userMessage(for: error)
            return false
        }
    }
}
