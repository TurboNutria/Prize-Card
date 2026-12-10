import MapKit
import SwiftUI

/// The venues of tournaments played, each opening its tournament. A strip
/// over the list, or the full height beside it on a wide page.
struct PlayMapView: View {
    private enum Constants {
        static let height: CGFloat = 180
        /// How much a lone venue shows around it; fitting one point zooms all the way in.
        static let singleVenueSpan: CLLocationDistance = 5_000
    }

    let venues: [PlayViewData.Venue]
    var fillsHeight = false

    @Environment(NavigationModel.self) private var navigation: NavigationModel?
    @ScaledMetric(relativeTo: .body) private var height = Constants.height

    var body: some View {
        Map(initialPosition: initialPosition, interactionModes: [.pan, .zoom]) {
            ForEach(venues) { venue in
                Annotation(venue.name, coordinate: venue.coordinate) {
                    VenuePinButton(name: venue.name) {
                        navigation?.path.append(.tournament(id: venue.id))
                    }
                }
            }
        }
        .mapStyle(.standard(pointsOfInterest: .excludingAll))
        .frame(height: fillsHeight ? nil : height)
        .clipShape(.containerRect)
    }

    private var initialPosition: MapCameraPosition {
        guard venues.count == 1, let venue = venues.first else { return .automatic }
        return .region(MKCoordinateRegion(
            center: venue.coordinate,
            latitudinalMeters: Constants.singleVenueSpan,
            longitudinalMeters: Constants.singleVenueSpan
        ))
    }
}
