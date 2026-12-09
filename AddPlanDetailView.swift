import SwiftUI

struct AddPlanDetailView: View {
    @Binding var plans: [ProgramItem]
    @Environment(\.dismiss) var dismiss

    @State private var title: String = ""
    @State private var description: String = ""
    @State private var location: String = ""
    @State private var date: Date = Date()

    var body: some View {
        Form {
            Section(header: Text("Novo Plano")) {
                TextField("Título", text: $title)
                TextField("Descrição", text: $description)
                TextField("Local", text: $location)
                DatePicker("Data", selection: $date, displayedComponents: [.date, .hourAndMinute])
            }
            Button("Adicionar") {
                let newPlan = ProgramItem(title: title, description: description, date: date, location: location)
                plans.append(newPlan)
                dismiss()
            }
        }
        .navigationTitle("Adicionar Plano")
    }
}
