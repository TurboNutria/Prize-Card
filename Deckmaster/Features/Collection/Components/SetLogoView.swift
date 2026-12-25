import SwiftUI

/// The lower field of a set tile: the set's logo, which already spells its
/// name. The name in text holds the space until the logo loads, with a spinner
/// while it does. A set TCGdex has no logo for gets drawn art if it's basic
/// Energy, or its name.
struct SetLogoView: View {
    static let tileHeight: CGFloat = 64

    private enum Constants {
        static let appearDuration = 0.2
    }

    let setID: String
    let name: String
    let logoURL: URL?
    let isComplete: Bool

    @Environment(\.artwork) private var artwork
    @ScaledMetric private var height: CGFloat
    @State private var logo: PlatformImage?
    @State private var isLoading = false

    /// `height` is at the default text size, and scales with it.
    init(setID: String, name: String, logoURL: URL?, isComplete: Bool, height: CGFloat = tileHeight) {
        self.setID = setID
        self.name = name
        self.logoURL = logoURL
        self.isComplete = isComplete
        _height = ScaledMetric(wrappedValue: height, relativeTo: .headline)
    }

    var body: some View {
        ZStack {
            if logoURL == nil {
                SetEnergyArtView(setID: setID, name: name)
            } else {
                SetNameFallback(name: name)
                    .opacity(logo == nil ? 1 : .zero)
            }
            if let logo {
                Image(platformImage: logo)
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .transition(.opacity)
                    .accessibilityHidden(true)
            }
        }
        .padding(.bottom, isComplete ? height * 0.3 : 0)
        .frame(maxWidth: .infinity, minHeight: height, maxHeight: height)
        .overlay(alignment: .bottomTrailing) {
            if isLoading {
                DelayedProgressView()
                    .controlSize(.small)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: name))
        .task(id: logoURL) {
            guard let logoURL else {
                logo = nil
                return
            }
            if let cached = artwork.cachedSetImage(logoURL) {
                logo = cached
                return
            }
            isLoading = true
            // A failed load leaves the name in text; the next appearance tries again.
            let loaded = try? await artwork.setImage(logoURL)
            isLoading = false
            guard let loaded else { return }
            withAnimation(.easeOut(duration: Constants.appearDuration)) {
                logo = loaded
            }
        }
    }
}

/// Keep the same lettering while a logo loads and when none is available.
struct SetNameFallback: View {
    let name: String

    var body: some View {
        Text(name)
            .font(.objectTitle)
            .multilineTextAlignment(.center)
            .lineLimit(3)
            .minimumScaleFactor(0.75)
    }
}
