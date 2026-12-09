import Foundation
import SwiftData
import Testing
import UIKit
@testable import Deckmaster

struct ProfileViewModelTests {
    private let context: ModelContext
    private let viewModel: ProfileViewModel

    init() throws {
        context = ModelContext(try StoreFactory.makeContainer(at: .inMemory))
        let profiles = SwiftDataProfileRepository(context: context)
        try profiles.saveProfile(name: "Aura", avatar: .card(id: "sv02-185"))
        viewModel = ProfileViewModel(
            saveProfile: SaveProfileUseCase(profiles: profiles),
            savePlayerID: SavePlayerIDUseCase(profiles: profiles),
            setSignatureDeck: SetSignatureDeckUseCase(profiles: profiles),
            name: "Aura",
            avatar: .card(id: "sv02-185")
        )
    }

    @Test func aNewNameIsTrimmedAndSaved() throws {
        viewModel.name = "  Ash "
        viewModel.commitName()

        #expect(viewModel.name == "Ash")
        #expect(try profile().name == "Ash")
        #expect(try profile().avatar == .card(id: "sv02-185"))
    }

    @Test func anEmptyNameGoesBackToTheSavedOne() throws {
        viewModel.name = "   "
        viewModel.commitName()

        #expect(viewModel.name == "Aura")
        #expect(try profile().name == "Aura")
    }

    @Test func aPhotoReplacesTheCard() async throws {
        await viewModel.setPhoto(try SamplePhoto.png(width: 900, height: 1600))

        let saved = try profile()
        #expect(saved.avatarCardID == nil)
        let photo = try #require(saved.avatarPhoto.flatMap(UIImage.init(data:)))
        #expect(photo.size == CGSize(width: AvatarPhoto.Constants.side, height: AvatarPhoto.Constants.side))
        #expect(viewModel.avatar == saved.avatar)
    }

    @Test func aCardReplacesThePhoto() async throws {
        await viewModel.setPhoto(try SamplePhoto.png(width: 600, height: 600))
        viewModel.chooseCard(id: "me06-003")

        #expect(try profile().avatarPhoto == nil)
        #expect(try profile().avatar == .card(id: "me06-003"))
    }

    @Test func removingLeavesNoAvatar() async throws {
        await viewModel.setPhoto(nil)

        #expect(viewModel.avatar == .none)
        #expect(try profile().avatar == .none)
    }

    @Test func dataThatIsNotAnImageKeepsTheAvatar() async throws {
        await viewModel.setPhoto(Data([0, 1, 2]))

        #expect(viewModel.saveError != nil)
        #expect(try profile().avatar == .card(id: "sv02-185"))
    }

    @Test func aPlayerIDKeepsOnlyItsDigits() throws {
        viewModel.playerID = "2847 193"
        viewModel.commitPlayerID()

        #expect(viewModel.playerID == "2847193")
        #expect(try profile().playerID == "2847193")
        #expect(try profile().name == "Aura")
    }

    @Test func anEmptyPlayerIDClearsIt() throws {
        viewModel.playerID = "2847193"
        viewModel.commitPlayerID()
        viewModel.playerID = "  "
        viewModel.commitPlayerID()

        #expect(viewModel.playerID.isEmpty)
        #expect(try profile().playerID == nil)
    }

    @Test func theSignatureDeckIsSavedAndCanBeCleared() throws {
        let deckID = UUID()
        viewModel.chooseSignatureDeck(id: deckID)
        #expect(viewModel.signatureDeckID == deckID)
        #expect(try profile().signatureDeckID == deckID)

        viewModel.chooseSignatureDeck(id: nil)
        #expect(try profile().signatureDeckID == nil)
    }

    private func profile() throws -> TrainerProfile {
        try #require(try context.fetch(FetchDescriptor<TrainerProfile>()).first)
    }
}
