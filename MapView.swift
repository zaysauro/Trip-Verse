import SwiftUI
import MapKit

struct MapEventPin: Identifiable, Equatable, Hashable {
    let id: UUID
    let title: String
    let tripName: String
    let date: Date?
    let notes: String?
    let coordinate: CLLocationCoordinate2D

    // Equatable
    static func == (lhs: MapEventPin, rhs: MapEventPin) -> Bool {
        lhs.id == rhs.id &&
        lhs.title == rhs.title &&
        lhs.tripName == rhs.tripName &&
        lhs.date == rhs.date &&
        lhs.notes == rhs.notes &&
        lhs.coordinate.latitude == rhs.coordinate.latitude &&
        lhs.coordinate.longitude == rhs.coordinate.longitude
    }

    // Hashable
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
        hasher.combine(title)
        hasher.combine(tripName)
        if let date = date { hasher.combine(date) }
        if let notes = notes { hasher.combine(notes) }
        hasher.combine(coordinate.latitude)
        hasher.combine(coordinate.longitude)
    }
}

struct MapView: View {
    @EnvironmentObject var tripData: TripData
    @State private var showAddEvent = false
    @State private var selectedMapItem: MKMapItem?
    @State private var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 0, longitude: 0),
        span: MKCoordinateSpan(latitudeDelta: 40, longitudeDelta: 40)
    )
    @State private var searchText = ""
    @State private var searchResults: [MKMapItem] = []
    @State private var showSearchResults = false
    @State private var selectedPin: MapEventPin?
    @State private var selectedTripName: String?

    var validEvents: [MapEventPin] {
        tripData.trips
            .flatMap { trip in
                trip.dayPlans.flatMap { day in
                    day.events.compactMap { event in
                        if let lat = event.latitude, let lon = event.longitude {
                            return MapEventPin(
                                id: event.id,
                                title: event.title,
                                tripName: trip.title,
                                date: day.date,
                                notes: event.description,
                                coordinate: CLLocationCoordinate2D(latitude: lat, longitude: lon)
                            )
                        }
                        return nil
                    }
                }
            }
    }

    var filteredPins: [MapEventPin] {
        if let tripName = selectedTripName {
            return validEvents.filter { $0.tripName == tripName }
        }
        return validEvents
    }

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                HStack {
                    TextField("Buscar lugar ou endereço...", text: $searchText, onCommit: searchForLocation)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .padding(.horizontal)
                    Button(action: searchForLocation) {
                        Image(systemName: "magnifyingglass")
                    }
                    .padding(.trailing)
                }
                .padding(.vertical, 4)
                if showSearchResults && !searchResults.isEmpty {
                    List(searchResults, id: \.self) { item in
                        Button(action: {
                            region.center = item.placemark.coordinate
                            selectedMapItem = item
                            showSearchResults = false
                            showAddEvent = true
                        }) {
                            VStack(alignment: .leading) {
                                Text(item.name ?? "Sem nome")
                                    .font(.headline)
                                Text(item.placemark.title ?? "")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                    .frame(maxHeight: 200)
                }
                ZStack {
                    Map(coordinateRegion: $region, interactionModes: .all, showsUserLocation: true, annotationItems: filteredPins) { pin in
                        MapAnnotation(coordinate: pin.coordinate) {
                            Button(action: { selectedPin = pin }) {
                                Image(systemName: "mappin.circle.fill")
                                    .font(.title)
                                    .foregroundColor(.red)
                            }
                            .accessibilityLabel(pin.title)
                        }
                    }
                    .ignoresSafeArea()
                }
            }
            .navigationTitle("Mapa")
            .sheet(item: $selectedPin) { pin in
                VStack(spacing: 16) {
                    Text(pin.title).font(.headline)
                    Text("Viagem: \(pin.tripName)").font(.subheadline)
                    if let date = pin.date {
                        Text("Data: \(formatDate(date))").font(.subheadline)
                    }
                    if let notes = pin.notes {
                        Text("Notas: \(notes)").font(.body).padding()
                    }
                    Button("Fechar") { selectedPin = nil }
                }
                .padding()
            }
            .sheet(isPresented: $showAddEvent) {
                if let mapItem = selectedMapItem {
                    AddEventToTripSheet(
                        mapItem: mapItem,
                        tripData: tripData,
                        onComplete: {
                            showAddEvent = false
                            selectedMapItem = nil
                        }
                    )
                }
            }
        }
    }

    func searchForLocation() {
        guard !searchText.isEmpty else { return }
        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = searchText
        let search = MKLocalSearch(request: request)
        search.start { response, error in
            if let items = response?.mapItems {
                self.searchResults = items
                self.showSearchResults = true
            }
        }
    }

    func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: date)
    }
}

struct AddEventToTripSheet: View {
    let mapItem: MKMapItem
    @ObservedObject var tripData: TripData
    var onComplete: () -> Void

    @State private var selectedTripID: UUID?
    @State private var title: String = ""
    @State private var date: Date = Date()
    @State private var notes: String = ""

    var body: some View {
        NavigationView {
            Form {
                Picker("Viagem", selection: $selectedTripID) {
                    ForEach(tripData.trips, id: \.id) { trip in
                        Text(trip.title).tag(Optional(trip.id))
                    }
                }
                .pickerStyle(.wheel)
                .padding(.vertical)
                
                TextField("Título do evento", text: $title)
                DatePicker("Data", selection: $date, displayedComponents: .date)
                TextField("Notas", text: $notes)
                Section {
                    Button("Adicionar evento") {
                        if let tripID = selectedTripID, let idx = tripData.trips.firstIndex(where: { $0.id == tripID }) {
                            let event = Event(
                                title: title.isEmpty ? (mapItem.name ?? "Novo evento") : title,
                                description: notes,
                                time: date,
                                locationName: mapItem.name ?? "",
                                latitude: mapItem.placemark.coordinate.latitude,
                                longitude: mapItem.placemark.coordinate.longitude
                            )
                            var trip = tripData.trips[idx]
                            if let dpIdx = trip.dayPlans.firstIndex(where: { Calendar.current.isDate($0.date, inSameDayAs: date) }) {
                                trip.dayPlans[dpIdx].events.append(event)
                            } else {
                                let newDayPlan = DayPlan(date: date, events: [event])
                                trip.dayPlans.append(newDayPlan)
                            }
                            tripData.trips[idx] = trip
                            onComplete()
                        }
                    }
                    .disabled(selectedTripID == nil)
                }
            }
            .navigationTitle("Novo Evento")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { onComplete() }
                }
            }
        }
    }
}
