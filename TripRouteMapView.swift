import SwiftUI
import MapKit

struct TripRouteMapView: View {
    let trip: TripModel

    var body: some View {
        Map {
            // Usa o índice do array como id, pois CLLocationCoordinate2D não é Hashable
            ForEach(Array(locations.enumerated()), id: \.offset) { index, location in
                Marker("📍", coordinate: location)
            }
            // Traça a linha entre os pontos
            if locations.count > 1 {
                MapPolyline(coordinates: locations)
                    .stroke(.blue, lineWidth: 3)
            }
        }
        .mapStyle(.standard)
        .navigationTitle(trip.title)
    }

    // Converte MyCoordinate → CLLocationCoordinate2D
    private var locations: [CLLocationCoordinate2D] {
        trip.locations.map { $0.clLocation }
    }
}
