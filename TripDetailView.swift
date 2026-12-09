import SwiftUI
import MapKit

struct TripDetailView: View {
    @Binding var trip: TripModel
    @EnvironmentObject var tripData: TripData
    @State private var showingEditTrip = false
    @State private var selectedDayPlan: DayPlan? = nil
    @State private var showingAddEvent = false
    @State private var showingMap = false

    var body: some View {
        VStack {
            TripHeaderView(trip: trip)
            
            Divider()
            
            DayPlansListView(trip: $trip, selectedDayPlan: $selectedDayPlan, onDelete: deleteDayPlan)
            
            Divider()
            
            ActionButtonsView(
                onEdit: { showingEditTrip = true },
                onAddDay: addNewDay,
                onMap: { showingMap = true }
            )
            .padding()
        }
        .sheet(item: $selectedDayPlan) { dayPlan in
            if let bindingDayPlan = binding(for: dayPlan) {
                DayPlanDetailView(trip: $trip, dayPlan: bindingDayPlan)
                    .environmentObject(tripData)
            } else {
                Text("Erro ao encontrar o dia")
            }
        }
        .sheet(isPresented: $showingEditTrip) {
            EditTripView(trip: $trip)
                .environmentObject(tripData)
        }
        .sheet(isPresented: $showingMap) {
            TripRouteMapView(trip: $trip)
                .environmentObject(tripData)
        }
    }
    
    struct TripHeaderView: View {
        let trip: TripModel
        
        var body: some View {
            VStack(alignment: .leading, spacing: 8) {
                Text(trip.title)
                    .font(.largeTitle)
                    .bold()
                if let destination = trip.destination, !destination.isEmpty {
                    Text("Destino: \(destination)")
                        .font(.title3)
                }
                Text("De \(formatDate(trip.startDate)) até \(formatDate(trip.endDate))")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            .padding()
        }
        
        private func formatDate(_ date: Date) -> String {
            let formatter = DateFormatter()
            formatter.dateStyle = .medium
            return formatter.string(from: date)
        }
    }
    
    struct DayPlansListView: View {
        @Binding var trip: TripModel
        @Binding var selectedDayPlan: DayPlan?
        let onDelete: (IndexSet) -> Void
        
        var body: some View {
            List {
                ForEach(trip.dayPlans.sorted(by: { $0.date < $1.date })) { dayPlan in
                    Button {
                        selectedDayPlan = dayPlan
                    } label: {
                        VStack(alignment: .leading) {
                            Text(formatDate(dayPlan.date))
                                .font(.headline)
                            if !dayPlan.events.isEmpty {
                                Text("\(dayPlan.events.count) evento(s)")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            } else {
                                Text("Nenhum evento")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            }
                        }
                    }
                }
                .onDelete(perform: onDelete)
            }
        }
        
        private func binding(for dayPlan: DayPlan) -> Binding<DayPlan>? {
            guard let index = trip.dayPlans.firstIndex(where: { $0.id == dayPlan.id }) else {
                return nil
            }
            return $trip.dayPlans[index]
        }
        
        private func formatDate(_ date: Date) -> String {
            let formatter = DateFormatter()
            formatter.dateStyle = .medium
            return formatter.string(from: date)
        }
    }
    
    struct ActionButtonsView: View {
        let onEdit: () -> Void
        let onAddDay: () -> Void
        let onMap: () -> Void
        
        var body: some View {
            HStack {
                Button {
                    onEdit()
                } label: {
                    Label("Editar Viagem", systemImage: "pencil")
                }
                Spacer()
                Button {
                    onAddDay()
                } label: {
                    Label("Novo Dia", systemImage: "plus.circle")
                }
                Spacer()
                Button {
                    onMap()
                } label: {
                    Label("Ver no Mapa", systemImage: "map")
                }
            }
        }
    }

    func binding(for dayPlan: DayPlan) -> Binding<DayPlan>? {
        guard let index = trip.dayPlans.firstIndex(where: { $0.id == dayPlan.id }) else {
            return nil
        }
        return $trip.dayPlans[index]
    }

    func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: date)
    }

    func addNewDay() {
        let newDay = DayPlan(date: Date(), events: [])
        trip.dayPlans.append(newDay)
    }

    func deleteDayPlan(at offsets: IndexSet) {
        trip.dayPlans.remove(atOffsets: offsets)
    }
}

struct Trip {
    var title: String
    var destination: String?
    var startDate: Date
    var endDate: Date
    var dayPlans: [DayPlan]
}
