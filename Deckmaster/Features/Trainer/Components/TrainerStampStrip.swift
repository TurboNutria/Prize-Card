import SwiftUI

/// The stamps in a row that scrolls sideways, each opening its tournament.
/// The newest finished tournament's stamp lands the first time it's shown.
struct TrainerStampStrip: View {
    private enum Constants {
        static let side: CGFloat = 82
        static let spacing: CGFloat = 10
        /// Room for a tilted stamp's corners.
        static let tiltMargin: CGFloat = 8
        /// How far a stamp rises over the strip as it drops onto the page.
        static let landingHeadroom: CGFloat = 40
        /// How much of the strip must show before a new stamp lands.
        static let visibleFraction = 0.8
    }

    let stamps: [TournamentStamp]

    @ScaledMetric(relativeTo: .body) private var side = Constants.side
    @AppStorage(StampLanding.storageKey) private var lastLandedID = ""
    @State private var landingID: UUID?

    var body: some View {
        Group {
            if stamps.count == 1, let stamp = stamps.first {
                GlassNavigationRow(value: .tournament(id: stamp.id)) {
                    ViewThatFits(in: .horizontal) {
                        HStack(spacing: Constants.spacing) {
                            artwork(stamp)
                            details(stamp)
                        }
                        VStack(alignment: .leading, spacing: Constants.spacing) {
                            artwork(stamp)
                            details(stamp)
                        }
                    }
                    .accessibilityElement(children: .combine)
                }
            } else {
                ScrollView(.horizontal) {
                    LazyHStack(spacing: Constants.spacing) {
                        ForEach(stamps) { stamp in
                            NavigationLink(value: Route.tournament(id: stamp.id)) {
                                artwork(stamp)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.vertical, Constants.tiltMargin)
                }
                .scrollIndicators(.hidden)
                .glassRowScroll(headroom: Constants.landingHeadroom)
            }
        }
        // Once the strip is really on screen: the Trainer page builds it while
        // it's still below the fold, and a tab kept alive in the background
        // would land the stamp where no one sees it. Measured from behind the
        // strip, so it's the page's scroll view that counts, not the strip's.
        .background {
            Color.clear.onScrollVisibilityChange(threshold: Constants.visibleFraction) { isVisible in
                if isVisible { landNewestStamp() }
            }
        }
    }

    private func artwork(_ stamp: TournamentStamp) -> some View {
        TournamentStampView(stamp: stamp, side: side)
            .landsLikeAStamp(stamp.id == landingID) { landingID = nil }
    }

    private func details(_ stamp: TournamentStamp) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(stamp.name).font(.headline)
            if let placing = stamp.placingText {
                Text(placing)
                    .monospacedDigit()
                    .accessibilityHidden(true)
            } else {
                Text(stamp.record.recordText)
                    .monospaced()
            }
        }
    }

    private func landNewestStamp() {
        guard let newest = newestFinishedID, newest.uuidString != lastLandedID else { return }
        // The first time the strip is seen, every stamp is already there:
        // only stamps earned after that land.
        if !lastLandedID.isEmpty { landingID = newest }
        lastLandedID = newest.uuidString
    }

    private var newestFinishedID: UUID? {
        stamps.first(where: \.isFinished)?.id
    }
}
