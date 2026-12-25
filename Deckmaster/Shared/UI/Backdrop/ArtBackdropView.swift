import SwiftUI

/// A backdrop in the colours of a page's art, once they've been read from it.
struct ArtBackdropView: View {
    let art: BackdropArt?
    let placeholder: DominantColors?
    let mood: BackdropMood

    @Environment(\.artwork) private var artwork
    @State private var colors: DominantColors?

    var body: some View {
        BackdropView(colors: colors ?? placeholder, mood: mood)
            .task(id: art) {
                guard let art else {
                    colors = nil
                    return
                }
                let sampled = await artwork.colors(of: art)
                guard !Task.isCancelled else { return }
                colors = sampled
            }
    }
}
