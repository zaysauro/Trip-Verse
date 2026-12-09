import SwiftUI

struct AddProgramItemView: View {
    @Environment(\.dismiss) var dismiss
    @Binding var programItems: [ProgramItem]

    @State private var title = ""
    @State private var startTime = Date()
    @State private var endTime = Date()
    @State private var locationName = ""
    @State private var notes = ""

    var isFormValid: Bool {
        !title.trimmingCharacters(in: .whitespaces).isEmpty &&
        startTime <= endTime
    }

    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Título")) {
                    TextField("Ex: Visita ao Museu", text: $title)
                        .textInputAutocapitalization(.words)
                        .disableAutocorrection(true)
                }
                Section(header: Text("Horário")) {
                    DatePicker("Início", selection: $startTime, displayedComponents: .hourAndMinute)
                        .onChange(of: startTime) { newValue in
                            if endTime < newValue {
                                endTime = newValue
                            }
                        }
                    DatePicker("Fim", selection: $endTime, displayedComponents: .hourAndMinute)
                        .onChange(of: endTime) { newValue in
                            if newValue < startTime {
                                endTime = startTime
                            }
                        }
                }
                Section(header: Text("Local")) {
                    TextField("Pesquisar local...", text: $locationName)
                        .textInputAutocapitalization(.words)
                        .disableAutocorrection(true)
                }
                Section(header: Text("Notas")) {
                    TextEditor(text: $notes)
                        .frame(minHeight: 100)
                }
            }
            .navigationTitle("Nova Programação")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Salvar") {
                        let item = ProgramItem(
                            title: title,
                            startTime: startTime,
                            endTime: endTime,
                            locationName: locationName,
                            notes: notes
                        )
                        programItems.append(item)
                        dismiss()
                    }
                    .disabled(!isFormValid)
                }
            }
        }
    }
}
