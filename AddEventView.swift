import SwiftUI
import MapKit

struct AddEventView: View {
    @Binding var dayPlan: DayPlan
    @Environment(\.dismiss) var dismiss
    @State private var title = ""
    @State private var description = ""
    @State private var time = Date()
    @State private var locationName = ""
    @State private var latitude: Double?
    @State private var longitude: Double?
    @State private var notes = ""
    @State private var showSearch = false
    @State private var searchText = ""

    var body: some View {
        NavigationStack {
            Form {
                TextField("Título", text: $title)
                TextField("Descrição", text: $description)
                DatePicker("Horário", selection: $time, displayedComponents: .hourAndMinute)
                TextField("Local", text: $locationName)
                    .onTapGesture { showSearch = true }
                TextField("Notas", text: $notes)
            }
            .navigationTitle("Novo Evento")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Salvar") {
                        let newEvent = Event(
                            title: title,
                            description: description,
                            time: time,
                            locationName: locationName,
                            latitude: latitude,
                            longitude: longitude,
                            notes: notes
                        )
                        dayPlan.events.append(newEvent)
                        dismiss()
                    }
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                }
            }
            .sheet(isPresented: $showSearch) {
                MapSearchSheet(searchText: $searchText) { item in
                    locationName = item.name ?? ""
                    latitude = item.placemark.coordinate.latitude
                    longitude = item.placemark.coordinate.longitude
                    showSearch = false
                }
            }
        }
    }
}
