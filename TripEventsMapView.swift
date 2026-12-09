import SwiftUI
import MapKit
import Foundation

struct TripEventsMapView: View {
    var trip: TripModel
    @State private var region: MKCoordinateRegion

    init(trip: TripModel) {
        self.trip = trip
        if let firstLocation = trip.locations.first {
            _region = State(initialValue: MKCoordinateRegion(
                center: firstLocation.clLocation,
                span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
            ))
        } else {
            _region = State(initialValue: MKCoordinateRegion(
                center: CLLocationCoordinate2D(latitude: 0, longitude: 0),
                span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
            ))
        }
    }

    var body: some View {
        Map(initialPosition: .region(region)) {
            ForEach(trip.locations, id: \.self) { location in
                Marker("Evento", coordinate: location.clLocation)
            }
        }
        .navigationTitle("Eventos no Mapa")
    }
}
