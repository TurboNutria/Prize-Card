import SwiftData
import SwiftUI

/// Compact width: a tab per section, each keeping its own pages.
struct CompactRootView: View {
    let navigation: NavigationModel
    let avatar: TrainerAvatar

    @Query private var avatarCards: [CatalogCard]
    @Environment(\.artwork) private var artwork
    @Environment(\.displayScale) private var displayScale
    @State private var trainerImage: Image?

    init(navigation: NavigationModel, avatar: TrainerAvatar) {
        self.navigation = navigation
        self.avatar = avatar
        let cardID = avatar.cardID ?? ""
        _avatarCards = Query(filter: #Predicate<CatalogCard> { $0.cardID == cardID })
    }

    var body: some View {
        TabView(selection: Binding { navigation.selection.section } set: { navigation.select(.section($0)) }) {
            ForEach([AppSection.collection, .decks, .play, .trainer]) { section in
                Tab(value: section) {
                    SidebarItemStackView(item: .section(section), navigation: navigation)
                } label: {
                    Label {
                        Text(section.title)
                    } icon: {
                        if section == .trainer, let trainerImage {
                            trainerImage
                        } else {
                            section.navigationImage(selected: navigation.selection.section == section)
                        }
                    }
                }
            }
            Tab(value: AppSection.search, role: .search) {
                SidebarItemStackView(item: .section(.search), navigation: navigation)
            }
        }
        .task(id: AvatarKey(avatar: avatar, url: avatarCards.first?.imageBaseURL, scale: displayScale)) {
            trainerImage = nil
            let image = await avatarImage()
            guard !Task.isCancelled else { return }
            trainerImage = image
        }
    }

    private struct AvatarKey: Equatable {
        let avatar: TrainerAvatar
        let url: URL?
        let scale: CGFloat
    }

    /// The native tab label needs a single image. Crop the same artwork as the sidebar.
    private func avatarImage() async -> Image? {
        let source: Image
        switch avatar {
        case .none:
            return nil
        case .photo(let data):
            guard let photo = await PlatformImage.decoded(from: data) else { return nil }
            source = Image(platformImage: photo)
        case .card:
            guard let url = avatarCards.first?.imageBaseURL,
                  let bitmap = try? await artwork.card(url, quality: .low).bitmap,
                  let crop = bitmap.cropping(to: CardArtworkCrop.rect(in: CGSize(width: bitmap.width, height: bitmap.height)))
            else { return nil }
            source = Image(decorative: crop, scale: 1)
        }
        let renderer = ImageRenderer(content: source.resizable().scaledToFill().frame(width: 24, height: 24).clipShape(.circle))
        renderer.scale = displayScale
        guard let image = renderer.platformImage else { return nil }
        #if os(iOS)
        // The tab bar reads the underlying image's rendering mode.
        return Image(uiImage: image.withRenderingMode(.alwaysOriginal))
        #else
        return Image(platformImage: image)
        #endif
    }
}
