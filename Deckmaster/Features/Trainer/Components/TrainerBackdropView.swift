import SwiftData
import SwiftUI

/// A soft mesh gradient behind the trainer's header in the colours of their
/// avatar, washed towards the page so the text stays readable, and fading
/// into it below the header. Theme tints while there's no picture.
struct TrainerBackdropView: View {
    private enum Constants {
        static let pageMix = 0.55
        static let themeMixes: [Double] = [0.7, 0.85, 0.75, 0.9, 0.8, 0.9, 0.85, 0.95, 0.9]
        static let appearDuration = 0.4
        static let meshSide = 3
        /// The middle point sits a little off centre so the blend feels drawn, not gridded.
        static let points: [SIMD2<Float>] = [
            [0, 0], [0.5, 0], [1, 0],
            [0, 0.5], [0.62, 0.42], [1, 0.5],
            [0, 1], [0.5, 1], [1, 1]
        ]
    }

    let avatar: TrainerAvatar
    let headerGeometry: HeaderGeometry

    @Query private var cards: [CatalogCard]
    @Environment(\.artwork) private var artwork
    @Environment(\.self) private var environment
    @State private var palette: [Color]?
    @State private var top: CGFloat = .zero

    init(avatar: TrainerAvatar, headerGeometry: HeaderGeometry) {
        self.avatar = avatar
        self.headerGeometry = headerGeometry
        let cardID = avatar.cardID ?? ""
        var descriptor = FetchDescriptor<CatalogCard>(predicate: #Predicate { $0.cardID == cardID })
        descriptor.fetchLimit = 1
        _cards = Query(descriptor)
    }

    var body: some View {
        ZStack(alignment: .top) {
            if let bottom = headerGeometry.bottom {
                let height = max(bottom - top + HeaderFadeMask.fadeLength, .zero)
                MeshGradient(
                    width: Constants.meshSide,
                    height: Constants.meshSide,
                    points: Constants.points,
                    colors: washed(palette ?? themeTints)
                )
                .frame(height: height)
                .backdropGrain()
                .mask { HeaderFadeMask(height: height) }
            }
        }
        .frame(maxHeight: .infinity, alignment: .top)
        .ignoresSafeArea()
        .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).minY } action: { top = $0 }
        .task(id: TaskID(avatar: avatar, cardURL: cards.first?.imageBaseURL)) {
            let colors = await sampledColors()
            withAnimation(.easeOut(duration: Constants.appearDuration)) {
                palette = colors?.map { Color(cgColor: $0) }
            }
        }
        .accessibilityHidden(true)
    }

    private struct TaskID: Equatable {
        let avatar: TrainerAvatar
        let cardURL: URL?
    }

    private func sampledColors() async -> [CGColor]? {
        switch avatar {
        case .photo(let data):
            guard let bitmap = PlatformImage(data: data)?.bitmap else { return nil }
            return await MeshPalette.colors(of: bitmap)
        case .card:
            guard let url = cards.first?.imageBaseURL,
                  let bitmap = try? await artwork.card(url, quality: .low).bitmap
            else { return nil }
            let crop = CardArtworkCrop.rect(in: CGSize(width: bitmap.width, height: bitmap.height))
            return await MeshPalette.colors(of: bitmap, crop: crop)
        case .none:
            return nil
        }
    }

    /// The theme's main colour in nine strengths, for a trainer with no picture.
    private var themeTints: [Color] {
        let accent = ThemeColor.themeAccent.resolve(in: environment)
        let page = ThemeColor.themeGroupedBackground.resolve(in: environment)
        return Constants.themeMixes.map { accent.mix(with: page, by: $0) }
    }

    /// Moved towards the page so the header's text keeps its contrast.
    private func washed(_ colors: [Color]) -> [Color] {
        guard palette != nil else { return colors }
        let page = ThemeColor.themeGroupedBackground.resolve(in: environment)
        return colors.map { $0.mix(with: page, by: Constants.pageMix) }
    }
}
