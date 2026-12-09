import SwiftUI

struct AddDayPlanView: View {
    @Binding var trip: TripPlan
    @Environment(\.dismiss) var dismiss
    @State private var date = Date()

    var body: some View {
        NavigationStack {
            Form {
                DatePicker("Data do dia", selection: $date, displayedComponents: .date)
            }
            .navigationTitle("Adicionar Dia")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Salvar") {
                        let newDay = DayPlan(date: date)
                        trip.dayPlans.append(newDay)
                        dismiss()
                    }
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                }
            }
        }
    }
}
