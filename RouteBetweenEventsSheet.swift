import SwiftUI
import MapKit

struct RouteBetweenEventsSheet: View {
    let events: [Event]
    @State private var selectedOriginID: UUID?
    @State private var selectedDestinationID: UUID?
    @State private var route: MKRoute?
    @State private var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 0, longitude: 0),
        span: MKCoordinateSpan(latitudeDelta: 0.1, longitudeDelta: 0.1)
    )

    var body: some View {
        NavigationView {
            VStack {
                Picker("Origem", selection: $selectedOriginID) {
                    ForEach(events, id: \.id) { event in
                        Text(event.title).tag(Optional(event.id))
                    }
                }
                .pickerStyle(.wheel)

                Picker("Destino", selection: $selectedDestinationID) {
                    ForEach(events, id: \.id) { event in
                        Text(event.title).tag(Optional(event.id))
                    }
                }
                .pickerStyle(.wheel)
                .padding(.bottom)

                if let route = route,
                   let origin = selectedOrigin,
                   let destination = selectedDestination {
                    ZStack {
                        Map(coordinateRegion: $region, annotationItems: [origin, destination]) { event in
                            MapAnnotation(coordinate: CLLocationCoordinate2D(latitude: event.latitude ?? 0, longitude: event.longitude ?? 0)) {
                                Image(systemName: "mappin.circle.fill")
                                    .font(.title)
                                    .foregroundColor(event.id == origin.id ? .green : .blue)
                            }
                        }
                        .frame(height: 250)
                        RoutePolyline(route: route)
                            .allowsHitTesting(false)
                            .frame(height: 250)
                            .opacity(0.7)
                    }
                }

                Button("Traçar rota") {
                    if let from = selectedOrigin, let to = selectedDestination {
                        calculateRoute(from: from, to: to)
                    }
                }
                .disabled(selectedOrigin == nil || selectedDestination == nil)
                .padding()
            }
            .navigationTitle("Rota entre Eventos")
            .padding()
        }
    }

    // Helpers para pegar o evento selecionado pelo ID
    var selectedOrigin: Event? {
        events.first(where: { $0.id == selectedOriginID })
    }
    var selectedDestination: Event? {
        events.first(where: { $0.id == selectedDestinationID })
    }

    func calculateRoute(from: Event, to: Event) {
        guard let startLat = from.latitude, let startLon = from.longitude,
              let endLat = to.latitude, let endLon = to.longitude else { return }

        let start = MKMapItem(placemark: MKPlacemark(coordinate: CLLocationCoordinate2D(latitude: startLat, longitude: startLon)))
        let end = MKMapItem(placemark: MKPlacemark(coordinate: CLLocationCoordinate2D(latitude: endLat, longitude: endLon)))
        let request = MKDirections.Request()
        request.source = start
        request.destination = end
        request.transportType = .automobile
        let directions = MKDirections(request: request)
        directions.calculate { response, error in
            if let first = response?.routes.first {
                self.route = first
                // Centra o mapa entre origem e destino
                let midLat = (startLat + endLat) / 2
                let midLon = (startLon + endLon) / 2
                self.region.center = CLLocationCoordinate2D(latitude: midLat, longitude: midLon)
            }
        }
    }
}

struct RoutePolyline: UIViewRepresentable {
    var route: MKRoute

    func makeUIView(context: Context) -> MKMapView {
        let mapView = MKMapView()
        let polyline = route.polyline
        mapView.addOverlay(polyline)
        mapView.delegate = context.coordinator
        return mapView
    }

    func updateUIView(_ uiView: MKMapView, context: Context) {
        uiView.removeOverlays(uiView.overlays)
        uiView.addOverlay(route.polyline)
    }

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    class Coordinator: NSObject, MKMapViewDelegate {
        func mapView(_ mapView: MKMapView, rendererFor overlay: MKOverlay) -> MKOverlayRenderer {
            if let polyline = overlay as? MKPolyline {
                let renderer = MKPolylineRenderer(polyline: polyline)
                renderer.strokeColor = .systemBlue
                renderer.lineWidth = 5
                return renderer
            }
            return MKOverlayRenderer()
        }
    }
}
