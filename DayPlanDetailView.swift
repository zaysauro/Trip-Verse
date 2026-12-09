import SwiftUI
import MapKit

struct DayPlanDetailView: View {
    var trip: TripModel
    var dayPlan: DayPlan
    
    var body: some View {
        VStack {
            List {
                ForEach(dayPlan.events) { event in
                    VStack(alignment: .leading) {
                        Text(event.title)
                            .font(.headline)
                        if let location = event.locationName {
                            Text(location)
                                .font(.subheadline)
                        }
                        HStack {
                            Text(formatTime(event.time))
                            if !event.description.isEmpty {
                                Text("· \(event.description)")
                                    .italic()
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle("Detalhes do Dia")
    }
    
    func formatTime(_ date: Date?) -> String {
        guard let date = date else { return "-" }
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}
