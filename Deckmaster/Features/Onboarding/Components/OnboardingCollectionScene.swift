import SwiftUI

/// The Collection tab in small: two binders and two sets filling up, with a
/// card just scanned.
struct OnboardingCollectionScene: View {
    private enum Constants {
        static let spacing: CGFloat = 12
        static let binderWidth: CGFloat = 76
        static let binderSpacing: CGFloat = 14
        static let nameSpacing: CGFloat = 6
        static let chipPadding: CGFloat = 10
        static let scanSymbol = "camera.viewfinder"
        static let scannedCardName = "Dragapult ex"
    }

    /// Built once: tiles take catalog models, and these stay out of any store.
    @State private var sets = OnboardingTourSamples.sets.map { Self.catalogSet($0) }

    var body: some View {
        OnboardingSceneCard {
            VStack(alignment: .leading, spacing: Constants.spacing) {
                HStack {
                    Text(.sidebarBindersHeader)
                        .font(.sectionTitle)
                    Spacer(minLength: Constants.spacing)
                    scanChip
                }
                HStack(alignment: .top, spacing: Constants.binderSpacing) {
                    ForEach(OnboardingTourSamples.binders, id: \.name) { binder in
                        VStack(alignment: .leading, spacing: Constants.nameSpacing) {
                            BinderCoverArtView(imageURLs: binder.cards, name: binder.name)
                            Text(verbatim: binder.name)
                                .font(.footnote.weight(.semibold))
                        }
                        .frame(width: Constants.binderWidth)
                    }
                    Spacer(minLength: .zero)
                }
                GlassEffectContainer {
                    HStack(alignment: .top, spacing: Constants.spacing) {
                        ForEach(Array(zip(sets, OnboardingTourSamples.sets)), id: \.1.id) { set, sample in
                            SetTileView(set: set, progress: Self.progress(of: sample))
                        }
                    }
                }
            }
        }
    }

    private var scanChip: some View {
        Label {
            Text(.onboardingCollectionScannedChip(Constants.scannedCardName))
        } icon: {
            Image(systemName: Constants.scanSymbol)
                .symbolTone(.collection)
        }
        .font(.caption.weight(.semibold))
        .lineLimit(1)
        .padding(Constants.chipPadding)
        .glassEffect(.regular, in: .capsule)
    }

    private static func catalogSet(_ sample: OnboardingTourSamples.SampleSet) -> CatalogSet {
        let set = CatalogSet(setID: sample.id, name: sample.name)
        set.ptcglCode = sample.code
        set.logoURL = sample.logoURL
        set.symbolURL = sample.symbolURL
        set.officialCardCount = sample.officialCount
        return set
    }

    private static func progress(of sample: OnboardingTourSamples.SampleSet) -> SetProgress {
        SetProgress(setID: sample.id, ownedCards: sample.owned, officialCards: sample.officialCount, lastAdded: .distantPast)
    }
}
