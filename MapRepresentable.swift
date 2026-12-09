import MapKit
import Foundation
import SwiftUI
import MapKit

struct MapRepresentable: View {
    @Binding var region: MKCoordinateRegion
    var annotations: [CLLocationCoordinate2D] = []
    @State private var trackingMode: MapUserTrackingMode = .follow

    struct Pin: Identifiable {
        let coordinate: CLLocationCoordinate2D
        let id: String
        init(coordinate: CLLocationCoordinate2D) {
            self.coordinate = coordinate
            self.id = "\(coordinate.latitude)-\(coordinate.longitude)"
        }
    }

    var pins: [Pin] {
        annotations.map { Pin(coordinate: $0) }
    }

    var body: some View {
        Map(
            coordinateRegion: $region,
            interactionModes: [.all],
            showsUserLocation: true,
            userTrackingMode: $trackingMode,
            annotationItems: pins
        ) { pin in
            MapMarker(coordinate: pin.coordinate, tint: .red)
        }
        .cornerRadius(16)
        .shadow(radius: 2)
    }
}

#Preview {
    MapRepresentable(
        region: .constant(MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 20.0, longitude: 0.0),
            span: MKCoordinateSpan(latitudeDelta: 90, longitudeDelta: 180)
        )),
        annotations: [
            CLLocationCoordinate2D(latitude: 35.68, longitude: 139.76), // Tokyo
            CLLocationCoordinate2D(latitude: 48.85, longitude: 2.35),   // Paris
            CLLocationCoordinate2D(latitude: -23.55, longitude: -46.63) // São Paulo
        ]
    )
}
