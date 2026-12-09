import MapKit
import SwiftData
import SwiftUI

/// Every tournament with a place, on a map that fills the page; a pin opens
/// its tournament. Online tournaments have no place, so they're left off.
struct VenueMapView: View {
    @Query(sort: \Tournament.date, order: .reverse) private var tournaments: [Tournament]
    @Environment(NavigationModel.self) private var navigation: NavigationModel?

    var body: some View {
        let venues = tournaments.compactMap(PlayViewData.Venue.init(tournament:))
        Map(initialPosition: .automatic) {
            ForEach(venues) { venue in
                Annotation(venue.name, coordinate: venue.coordinate) {
                    VenuePinButton(name: venue.name) {
                        navigation?.path.append(.tournament(id: venue.id))
                    }
                }
            }
        }
        .mapStyle(.standard(pointsOfInterest: .excludingAll))
        .mapControls {
            MapCompass()
            MapScaleView()
        }
        .ignoresSafeArea(edges: .bottom)
        .navigationTitle(.venueMapTitle)
        .inlineNavigationTitle()
    }
}
