import Foundation
import SwiftData
import Testing
@testable import Deckmaster

struct ScannerViewModelTests {
    private let context: ModelContext
    private let matcher = FakeCardMatcher()
    private let loader = FakeCardDetailsLoader()
    private let camera = FakeCameraAccess()
    private let viewModel: ScannerViewModel

    private let masquerain = CollectibleCard(cardID: "me06-003", setID: "me06", name: "Masquerain", functionalKey: nil)
    private let iono = CollectibleCard(cardID: "sv02-185", setID: "sv02", name: "Iono", functionalKey: .trainer(name: "Iono"))

    init() throws {
        context = ModelContext(try StoreFactory.makeContainer(at: .inMemory))
        viewModel = ScannerViewModel(
            destination: .collection(AddCardCopiesUseCase(collection: SwiftDataCollectionRepository(context: context))),
            matchScannedCard: MatchScannedCardUseCase(matcher: matcher),
            loadCardDetails: LoadCardDetailsUseCase(cardDetails: loader),
            requestCameraAccess: RequestCameraAccessUseCase(camera: camera)
        )
    }

    @Test func cameraAccessIsUnknownUntilAsked() async {
        #expect(viewModel.isCameraAllowed == nil)

        camera.isAllowed.value = false
        await viewModel.checkCameraAccess()

        #expect(viewModel.isCameraAllowed == false)
    }

    @Test func anExactReadShowsTheCardAtOnce() async {
        await read(ScanMatch(card: masquerain, isExact: true))
        #expect(viewModel.status == .matched(ScanMatch(card: masquerain, isExact: true)))
    }

    @Test func anInexactReadNeedsASecondAgreeingReading() async {
        let match = ScanMatch(card: iono, isExact: false)
        await read(match)
        #expect(viewModel.status == .lookingForCard)

        await read(match)
        #expect(viewModel.status == .matched(match))
    }

    @Test func repeatedTextConfirmsOnceWithOneLookupAndClearsAfterAMiss() async {
        let match = ScanMatch(card: masquerain, isExact: false)
        let lines = ["SVP EN", "085"]
        viewModel.isContinuous = true
        matcher.results.value = [match, nil, match]

        await viewModel.process(lines)
        #expect(viewModel.addedCount == 0)
        await viewModel.process(lines)
        await viewModel.process(lines)
        #expect(viewModel.addedCount == 1)
        #expect(matcher.results.value.count == 2)

        await viewModel.process([])
        await viewModel.process(lines)
        #expect(matcher.results.value.isEmpty)
    }

    @Test func addingRecordsTheSessionAndWritesTheCollection() async throws {
        await read(ScanMatch(card: masquerain, isExact: true))
        viewModel.selectedVariant = .reverse
        viewModel.addCurrentCard()
        viewModel.addCurrentCard()

        #expect(viewModel.session.map(\.count) == [2])
        #expect(viewModel.addedCount == 2)
        let rows = try context.fetch(FetchDescriptor<OwnedCard>())
        #expect(rows.map(\.quantity) == [2])
        #expect(rows.first?.variant == .reverse)
    }

    @Test func undoRemovesWhatTheSessionAdded() async throws {
        await read(ScanMatch(card: masquerain, isExact: true))
        viewModel.addCurrentCard()
        let entry = try #require(viewModel.session.first)

        viewModel.undo(entry)

        #expect(viewModel.session.isEmpty)
        #expect(try context.fetchCount(FetchDescriptor<OwnedCard>()) == 0)
    }

    @Test func reviewAddsAndRemovesOneCopyAtATime() async throws {
        await read(ScanMatch(card: masquerain, isExact: true))
        viewModel.addCurrentCard()
        var entry = try #require(viewModel.session.first)

        viewModel.addCopy(of: entry)
        viewModel.addCopy(of: entry)
        #expect(viewModel.session.first?.count == 3)

        entry = try #require(viewModel.session.first)
        viewModel.removeCopy(of: entry)
        #expect(viewModel.session.first?.count == 2)
        #expect(try context.fetch(FetchDescriptor<OwnedCard>()).map(\.quantity) == [2])
    }

    @Test func removingTheLastCopyRemovesTheLine() async throws {
        await read(ScanMatch(card: masquerain, isExact: true))
        viewModel.addCurrentCard()
        let entry = try #require(viewModel.session.first)

        viewModel.removeCopy(of: entry)

        #expect(viewModel.session.isEmpty)
        #expect(try context.fetchCount(FetchDescriptor<OwnedCard>()) == 0)
    }

    @Test func continuousModeAddsEachCardOnceWhileItStaysInView() async throws {
        viewModel.isContinuous = true
        let match = ScanMatch(card: masquerain, isExact: true)
        await read(match)
        await read(match)
        await read(match)

        #expect(viewModel.addedCount == 1)
    }

    @Test func continuousModeAddsTheSameCardAgainAfterItLeaves() async throws {
        viewModel.isContinuous = true
        let match = ScanMatch(card: masquerain, isExact: true)
        await read(match)
        for _ in 0..<ScannerViewModel.Constants.readingsUntilCardLeft { await read(nil) }
        await read(match)

        #expect(viewModel.addedCount == 2)
    }

    @Test func enablingAutoAddAfterAManualAddDoesNotDuplicateTheCard() async {
        let match = ScanMatch(card: masquerain, isExact: true)
        await read(match)
        viewModel.addCurrentCard()
        viewModel.isContinuous = true
        await read(match)
        #expect(viewModel.addedCount == 1)
    }

    @Test func guideResetsWhileTheLastMatchRemainsAvailable() async {
        let match = ScanMatch(card: iono, isExact: true)
        await read(match)
        await read(nil)
        #expect(viewModel.isCardInView)
        for _ in 1..<ScannerViewModel.Constants.readingsUntilCardLeft { await read(nil) }
        #expect(viewModel.isCardInView == false)
        #expect(viewModel.status == .matched(match))
        await read(match)
        #expect(viewModel.isCardInView)
    }

    @Test func aBriefMisreadKeepsTheCardOnScreen() async {
        let match = ScanMatch(card: masquerain, isExact: true)
        await read(match)
        await read(nil)

        #expect(viewModel.status == .matched(match))
    }

    @Test func theCardStaysAfterItLeavesTheCamera() async {
        let match = ScanMatch(card: masquerain, isExact: true)
        await read(match)
        for _ in 0..<ScannerViewModel.Constants.readingsUntilCardLeft * 2 { await read(nil) }

        #expect(viewModel.status == .matched(match))
    }

    @Test func theNextCardReplacesTheKeptOne() async {
        await read(ScanMatch(card: masquerain, isExact: true))
        for _ in 0..<ScannerViewModel.Constants.readingsUntilCardLeft { await read(nil) }
        await read(ScanMatch(card: iono, isExact: true))

        #expect(viewModel.status == .matched(ScanMatch(card: iono, isExact: true)))
    }

    @Test func rereadingTheSameCardKeepsTheChosenVariant() async {
        await read(ScanMatch(card: iono, isExact: false))
        await read(ScanMatch(card: iono, isExact: false))
        viewModel.selectedVariant = .reverse
        await read(ScanMatch(card: iono, isExact: true))

        #expect(viewModel.selectedVariant == .reverse)
    }

    @Test func aNewCardResetsTheVariant() async {
        await read(ScanMatch(card: masquerain, isExact: true))
        viewModel.selectedVariant = .reverse
        await read(ScanMatch(card: iono, isExact: true))

        #expect(viewModel.selectedVariant == .normal)
    }

    @Test func aBinderGetsEachCardOnceAndNotTheCollection() async throws {
        let (binderID, scanner) = try makeBinderScanner(containing: [])
        await read(ScanMatch(card: masquerain, isExact: true), into: scanner)
        scanner.addCurrentCard()
        scanner.addCurrentCard()

        #expect(scanner.addedCount == 1)
        #expect(!scanner.canAdd(masquerain.cardID))
        #expect(try binder(binderID).uniqueCardIDs == [masquerain.cardID])
        #expect(try context.fetchCount(FetchDescriptor<OwnedCard>()) == 0)
    }

    @Test func aBinderTurnsAwayACardItAlreadyHolds() async throws {
        let (binderID, scanner) = try makeBinderScanner(containing: [masquerain])
        scanner.isContinuous = true
        await read(ScanMatch(card: masquerain, isExact: true), into: scanner)

        #expect(scanner.session.isEmpty)
        #expect(try binder(binderID).uniqueCardIDs == [masquerain.cardID])
    }

    @Test func undoTakesTheCardBackOutOfTheBinder() async throws {
        let (binderID, scanner) = try makeBinderScanner(containing: [iono])
        await read(ScanMatch(card: masquerain, isExact: true), into: scanner)
        scanner.addCurrentCard()
        let entry = try #require(scanner.session.first)

        scanner.addCopy(of: entry)
        #expect(scanner.session.first?.count == 1)

        scanner.undo(entry)
        #expect(scanner.session.isEmpty)
        #expect(scanner.canAdd(masquerain.cardID))
        #expect(try binder(binderID).uniqueCardIDs == [iono.cardID])
    }

    private func makeBinderScanner(containing cards: [CollectibleCard]) throws -> (UUID, ScannerViewModel) {
        let binders = SwiftDataBinderRepository(context: context)
        let binderID = try binders.createBinder(name: "Favourites")
        try binders.add(cards, toBinder: binderID)
        let scanner = ScannerViewModel(
            destination: .binder(
                binderID,
                containing: Set(cards.map(\.cardID)),
                add: AddCardsToBinderUseCase(binders: binders),
                remove: RemoveCardFromBinderUseCase(binders: binders)
            ),
            matchScannedCard: MatchScannedCardUseCase(matcher: matcher),
            loadCardDetails: LoadCardDetailsUseCase(cardDetails: loader),
            requestCameraAccess: RequestCameraAccessUseCase(camera: camera)
        )
        return (binderID, scanner)
    }

    private func binder(_ binderID: UUID) throws -> Binder {
        let binders = try context.fetch(FetchDescriptor<Binder>(predicate: #Predicate { $0.uuid == binderID }))
        return try #require(binders.first)
    }

    private func read(_ match: ScanMatch?, into scanner: ScannerViewModel? = nil) async {
        matcher.results.value = [match]
        await (scanner ?? viewModel).process(match.map { [$0.card.name] } ?? [])
    }
}
