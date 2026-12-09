import SwiftUI
import MapKit

struct AddEditEventSheet: View {
    @Binding var trip: TripPlan
    @Binding var dayPlan: DayPlan
    var eventToEdit: Event?

    @Environment(\.presentationMode) var presentationMode
    @State private var title: String = ""
    @State private var description: String = ""
    @State private var time: Date = Date()
    @State private var locationName: String = ""
    @State private var latitude: Double?
    @State private var longitude: Double?
    @State private var showMapSearch = false
    @State private var searchText = ""
    @State private var searchResults: [MKMapItem] = []

    var isEditing: Bool { eventToEdit != nil }

    var body: some View {
        NavigationView {
            Form {
                TextField("Nome do programa", text: $title)
                TextField("Notas", text: $description)
                DatePicker("Data e hora", selection: $time)
                HStack {
                    TextField("Local", text: $locationName)
                    Button("Buscar", action: { showMapSearch = true })
                }
                if let lat = latitude, let lon = longitude {
                    Text("Coordenadas: \(lat), \(lon)").font(.caption)
                }
            }
            .navigationTitle(isEditing ? "Editar Evento" : "Novo Evento")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { presentationMode.wrappedValue.dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(isEditing ? "Salvar" : "Adicionar") {
                        let event = Event(
                            title: title,
                            description: description,
                            time: time,
                            locationName: locationName,
                            latitude: latitude,
                            longitude: longitude
                        )
                        if let idx = dayPlan.events.firstIndex(where: { $0.id == eventToEdit?.id }) {
                            dayPlan.events[idx] = event
                        } else {
                            dayPlan.events.append(event)
                        }
                        if let dayIdx = trip.dayPlans.firstIndex(where: { $0.id == dayPlan.id }) {
                            trip.dayPlans[dayIdx] = dayPlan
                        }
                        presentationMode.wrappedValue.dismiss()
                    }
                    .disabled(title.isEmpty)
                }
            }
            .sheet(isPresented: $showMapSearch) {
                MapSearchSheet(
                    searchText: $searchText,
                    onSelect: { item in
                        locationName = item.name ?? ""
                        latitude = item.placemark.coordinate.latitude
                        longitude = item.placemark.coordinate.longitude
                        showMapSearch = false
                    }
                )
            }
        }
        .onAppear {
            if let e = eventToEdit {
                title = e.title
                description = e.description
                time = e.time
                locationName = e.locationName ?? ""
                latitude = e.latitude
                longitude = e.longitude
            }
        }
    }
}
