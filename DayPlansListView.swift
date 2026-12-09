import SwiftUI

struct DayPlansListView: View {
    var trip: Trip
    @State private var plans: [ProgramItem] = []

    var body: some View {
        List {
            ForEach(plans) { plan in
                VStack(alignment: .leading) {
                    Text(plan.title)
                        .font(.headline)
                    Text(plan.description)
                        .font(.subheadline)
                    Text("Local: \(plan.location)")
                        .font(.caption)
                        .foregroundColor(.gray)
                    Text("Data: \(plan.date.formatted(date: .abbreviated, time: .shortened))")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
            }
        }
        .navigationTitle("Planos do Dia")
        .onAppear {
            // Exemplo de planos (pode ser substituído por dados reais)
            plans = [
                ProgramItem(title: "Visitar Museu", description: "Museu de Arte Moderna", date: Date(), location: "Centro"),
                ProgramItem(title: "Almoço", description: "Restaurante Local", date: Date(), location: "Rua Principal")
            ]
        }
    }
}
