import Foundation
import SwiftData
import Testing
import UIKit
@testable import Deckmaster

struct OnboardingViewModelTests {
    private let context: ModelContext
    private let profiles: SwiftDataProfileRepository

    init() throws {
        context = ModelContext(try StoreFactory.makeContainer(at: .inMemory))
        profiles = SwiftDataProfileRepository(context: context)
    }

    @Test func downloadingReportsProgressAndEndsReady() async {
        let viewModel = makeViewModel(FakeCatalogIndexer(.succeed(sets: 4)))
        await viewModel.download()

        #expect(viewModel.downloadState == .ready)
    }

    @Test func aFailedDownloadShowsAMessageAndCanBeRetried() async {
        let indexer = FakeCatalogIndexer(.fail(CatalogIndexError.incomplete(setIDs: ["sv02"])))
        let viewModel = makeViewModel(indexer)

        await viewModel.download()
        #expect(viewModel.downloadState == .failed(.errorCatalogIncompleteMessage))

        indexer.behaviour.value = .succeed(sets: 1)
        await viewModel.download()
        #expect(viewModel.downloadState == .ready)
        #expect(indexer.runs.value == 2)
    }

    @Test func cancellingIsNotAnError() async {
        let indexer = FakeCatalogIndexer(.waitForCancellation)
        let viewModel = makeViewModel(indexer)

        let task = Task { await viewModel.download() }
        while indexer.runs.value == 0 { await Task.yield() }
        task.cancel()
        await task.value

        #expect(viewModel.downloadState == .idle)
    }

    @Test func startNeedsOnlyAName() async {
        let viewModel = makeViewModel(FakeCatalogIndexer(.succeed(sets: 1)))
        viewModel.name = "Aura"
        #expect(viewModel.canStart)
        #expect(!viewModel.canChooseCard)

        await viewModel.download()
        #expect(viewModel.canStart)

        viewModel.name = "   "
        #expect(!viewModel.canStart)
    }

    @Test func finishingSavesTheTrimmedNameAndPhoto() async throws {
        let viewModel = makeViewModel(FakeCatalogIndexer(.succeed(sets: 1)))
        await viewModel.download()
        viewModel.name = "  Aura "
        await viewModel.setPhoto(try SamplePhoto.png(width: 1200, height: 800))

        #expect(viewModel.finish())

        let saved = try #require(try context.fetch(FetchDescriptor<TrainerProfile>()).first)
        #expect(saved.name == "Aura")
        let avatar = try #require(saved.avatarPhoto.flatMap(UIImage.init(data:)))
        #expect(avatar.size == CGSize(width: AvatarPhoto.Constants.side, height: AvatarPhoto.Constants.side))
    }

    @Test func anyCardCanBeChosenOnceTheIndexIsReady() async throws {
        let viewModel = makeViewModel(FakeCatalogIndexer(.succeed(sets: 1)))
        #expect(!viewModel.canChooseCard)

        await viewModel.download()
        #expect(viewModel.canChooseCard)

        viewModel.name = "Aura"
        viewModel.chooseCard(id: "sv02-185")
        #expect(viewModel.finish())

        let saved = try #require(try context.fetch(FetchDescriptor<TrainerProfile>()).first)
        #expect(saved.avatar == .card(id: "sv02-185"))
    }

    @Test func finishingAfterACatalogFailureStillSavesTheProfile() async throws {
        let viewModel = makeViewModel(FakeCatalogIndexer(.fail(CatalogIndexError.incomplete(setIDs: ["sv02"]))))
        viewModel.name = "Aura"
        await viewModel.download()

        #expect(viewModel.downloadState == .failed(.errorCatalogIncompleteMessage))
        #expect(viewModel.finish())
        #expect(try context.fetchCount(FetchDescriptor<TrainerProfile>()) == 1)
    }

    @Test func aSavedProfileFillsTheFormAndStartSavesEditsIntoIt() async throws {
        insertProfile("Aura", createdAt: .distantPast)
        let viewModel = makeViewModel(FakeCatalogIndexer(.succeed(sets: 1)))
        await viewModel.download()

        viewModel.showSavedProfile(name: "Aura", avatar: .card(id: "sv02-185"))
        #expect(viewModel.name == "Aura")
        #expect(viewModel.avatar == .card(id: "sv02-185"))
        #expect(viewModel.isShowingSavedProfile)

        viewModel.name = "Aura S."
        #expect(viewModel.finish())
        #expect(try context.fetch(FetchDescriptor<TrainerProfile>()).map(\.name) == ["Aura S."])
    }

    @Test func aProfileThatArrivesAfterTypingIsKept() async throws {
        let viewModel = makeViewModel(FakeCatalogIndexer(.succeed(sets: 1)))
        await viewModel.download()
        viewModel.name = "Typed on the Mac"

        insertProfile("From the phone", createdAt: .distantPast)
        viewModel.showSavedProfile(name: "From the phone", avatar: .none)
        #expect(viewModel.name == "Typed on the Mac", "The form is not replaced under the trainer")

        #expect(viewModel.finish())
        #expect(try context.fetch(FetchDescriptor<TrainerProfile>()).map(\.name) == ["From the phone"])
    }

    @Test func aPlayerIDIsOptionalAndSavedAsDigits() async throws {
        let viewModel = makeViewModel(FakeCatalogIndexer(.succeed(sets: 1)))
        await viewModel.download()
        viewModel.name = "Aura"
        #expect(viewModel.canStart, "Starting doesn't wait for a Player ID")

        viewModel.playerID = " 284-7193 "
        #expect(viewModel.finish())

        let saved = try #require(try context.fetch(FetchDescriptor<TrainerProfile>()).first)
        #expect(saved.playerID == "2847193")
    }

    @Test func aSavedProfileShowsItsPlayerIDAndAnEmptyFieldClearsIt() async throws {
        insertProfile("Aura", createdAt: .distantPast)
        let viewModel = makeViewModel(FakeCatalogIndexer(.succeed(sets: 1)))
        await viewModel.download()
        try SwiftDataProfileRepository(context: context).savePlayerID("2847193")

        viewModel.showSavedProfile(name: "Aura", avatar: .none, playerID: "2847193")
        #expect(viewModel.playerID == "2847193")

        viewModel.playerID = ""
        #expect(viewModel.finish())
        #expect(try context.fetch(FetchDescriptor<TrainerProfile>()).first?.playerID == nil)
    }

    @Test func aPlayerIDTypedBeforeASyncedProfileArrivesIsAddedToIt() async throws {
        let viewModel = makeViewModel(FakeCatalogIndexer(.succeed(sets: 1)))
        await viewModel.download()
        viewModel.name = "Typed on the Mac"
        viewModel.playerID = "2847193"

        insertProfile("From the phone", createdAt: .distantPast)
        #expect(viewModel.finish())

        let saved = try #require(try context.fetch(FetchDescriptor<TrainerProfile>()).first)
        #expect(saved.name == "From the phone")
        #expect(saved.playerID == "2847193")
    }

    @Test func checkingICloudLastsUntilTheImportEndsOrAProfileShows() {
        let monitor = FakeCloudImportMonitor(isFirstImportPending: true)
        let viewModel = makeViewModel(FakeCatalogIndexer(.succeed(sets: 1)), monitor: monitor)
        #expect(viewModel.isCheckingICloud)

        monitor.isFirstImportPending = false
        #expect(!viewModel.isCheckingICloud)

        monitor.isFirstImportPending = true
        viewModel.showSavedProfile(name: "Aura", avatar: .none)
        #expect(!viewModel.isCheckingICloud)
    }

    @Test func theTourGoesPageByPageAndSkipLandsOnTheTrainer() {
        let viewModel = makeViewModel(FakeCatalogIndexer(.succeed(sets: 1)))
        #expect(viewModel.step == .welcome)

        viewModel.advance()
        viewModel.advance()
        #expect(viewModel.step == .decks)
        viewModel.goBack()
        #expect(viewModel.step == .collection)

        viewModel.skipTour()
        #expect(viewModel.step == .trainer)
        viewModel.advance()
        #expect(viewModel.step == .trainer)
    }

    @Test func theFirstStepOnlyComesFromSaving() {
        let viewModel = makeViewModel(FakeCatalogIndexer(.succeed(sets: 1)))
        viewModel.skipTour()
        viewModel.show(.firstStep)
        #expect(viewModel.step == .trainer)

        viewModel.saveAndContinue()
        #expect(viewModel.step == .trainer)

        viewModel.name = "Aura"
        viewModel.saveAndContinue()
        #expect(viewModel.step == .firstStep)
        viewModel.goBack()
        #expect(viewModel.step == .firstStep)
    }

    @Test func aProfileFromICloudDuringTheTourOffersWelcomeBack() throws {
        let viewModel = makeViewModel(FakeCatalogIndexer(.succeed(sets: 1)))
        viewModel.advance()
        #expect(!viewModel.showsWelcomeBack)

        insertProfile("Aura", createdAt: .now)
        viewModel.showSavedProfile(name: "Aura", avatar: .none)
        #expect(viewModel.showsWelcomeBack)
        #expect(viewModel.finish())
        #expect(try context.fetch(FetchDescriptor<TrainerProfile>()).count == 1)

        viewModel.showTourAnyway()
        #expect(!viewModel.showsWelcomeBack)
        #expect(viewModel.step == .collection)
    }

    @Test func aProfileFromICloudOnTheTrainerPageJustFillsTheForm() {
        let viewModel = makeViewModel(FakeCatalogIndexer(.succeed(sets: 1)))
        viewModel.skipTour()
        viewModel.showSavedProfile(name: "Aura", avatar: .none)

        #expect(!viewModel.showsWelcomeBack)
        #expect(viewModel.name == "Aura")
    }

    @Test func suggestionsAreCreditedToAppleIntelligenceOnlyWhereItRuns() {
        let advisor = FakeDeckAdvisor()
        #expect(makeViewModel(FakeCatalogIndexer(.succeed(sets: 1)), advisor: advisor).explainsSuggestions)

        advisor.availabilityBox.value = .deviceNotEligible
        #expect(!makeViewModel(FakeCatalogIndexer(.succeed(sets: 1)), advisor: advisor).explainsSuggestions)
    }

    @Test func startingAgainLeavesARunningOrFinishedDownloadAlone() async {
        let indexer = FakeCatalogIndexer(.succeed(sets: 1))
        let viewModel = makeViewModel(indexer)
        await viewModel.download()

        viewModel.startDownloadIfNeeded()
        await Task.yield()
        #expect(indexer.runs.value == 1)
        #expect(viewModel.downloadState == .ready)
    }

    private func insertProfile(_ name: String, createdAt: Date) {
        let profile = TrainerProfile(name: name)
        profile.createdAt = createdAt
        context.insert(profile)
        try? context.save()
    }

    private func makeViewModel(
        _ indexer: FakeCatalogIndexer,
        monitor: FakeCloudImportMonitor = FakeCloudImportMonitor(),
        advisor: FakeDeckAdvisor? = nil
    ) -> OnboardingViewModel {
        OnboardingViewModel(
            downloadCatalog: DownloadCatalogUseCase(indexer: indexer),
            saveProfile: SaveProfileUseCase(profiles: profiles),
            createProfile: CreateProfileIfMissingUseCase(profiles: profiles),
            firstCloudImport: FirstCloudImportUseCase(monitor: monitor),
            savePlayerID: SavePlayerIDUseCase(profiles: profiles),
            advisorAvailability: advisor.map { AdvisorAvailabilityUseCase(advisor: $0) }
        )
    }
}
