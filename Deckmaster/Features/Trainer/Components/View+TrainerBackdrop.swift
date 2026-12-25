import SwiftData
import SwiftUI

extension View {
    /// The backdrop in the colours of the trainer's avatar, or the theme's
    /// while there's no picture.
    func trainerBackdrop(_ avatar: TrainerAvatar, mood: BackdropMood = .lively) -> some View {
        modifier(TrainerBackdrop(avatar: avatar, mood: mood))
    }
}

private struct TrainerBackdrop: ViewModifier {
    let avatar: TrainerAvatar
    let mood: BackdropMood

    @Query private var cards: [CatalogCard]

    init(avatar: TrainerAvatar, mood: BackdropMood) {
        self.avatar = avatar
        self.mood = mood
        let cardID = avatar.cardID ?? ""
        var descriptor = FetchDescriptor<CatalogCard>(predicate: #Predicate { $0.cardID == cardID })
        descriptor.fetchLimit = 1
        _cards = Query(descriptor)
    }

    func body(content: Content) -> some View {
        content.artBackdrop(art, mood: mood)
    }

    private var art: BackdropArt? {
        switch avatar {
        case .photo(let data): .photo(data)
        case .card: cards.first?.imageBaseURL.map { .cards([$0]) }
        case .none: nil
        }
    }
}
