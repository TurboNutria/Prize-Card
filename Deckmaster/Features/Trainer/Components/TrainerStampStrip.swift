import SwiftUI

/// The stamps in a row that scrolls sideways, each opening its tournament.
struct TrainerStampStrip: View {
    private enum Constants {
        static let side: CGFloat = 76
        static let spacing: CGFloat = 10
        /// Room for a tilted stamp's corners, which the scroll view would clip.
        static let tiltMargin: CGFloat = 8
    }

    let stamps: [TournamentStamp]

    @ScaledMetric(relativeTo: .body) private var side = Constants.side

    var body: some View {
        ScrollView(.horizontal) {
            LazyHStack(spacing: Constants.spacing) {
                ForEach(stamps) { stamp in
                    NavigationLink(value: Route.tournament(id: stamp.id)) {
                        TournamentStampView(stamp: stamp, side: side)
                    }
                    .buttonStyle(.plain)
                    .routeZoomTarget(.tournament(id: stamp.id))
                }
            }
            .padding(Constants.tiltMargin)
        }
        .scrollIndicators(.hidden)
        .scrollClipDisabled()
    }
}
