import SwiftUI
import MapKit

struct MapSearchSheet: View {
    @Binding var searchText: String
    var onSelect: (MKMapItem) -> Void
    @State private var results: [MKMapItem] = []

    var body: some View {
        NavigationStack {
            VStack {
                TextField("Buscar local...", text: $searchText, onCommit: search)
                    .textFieldStyle(.roundedBorder)
                    .padding()
                List(results, id: \.self) { item in
                    Button {
                        onSelect(item)
                    } label: {
                        VStack(alignment: .leading) {
                            Text(item.name ?? "Sem nome")
                            Text(item.placemark.title ?? "")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }
            .navigationTitle("Buscar Local")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Fechar") { onSelect(results.first ?? MKMapItem()) }
                }
            }
        }
    }

    func search() {
        guard !searchText.isEmpty else { return }
        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = searchText
        let search = MKLocalSearch(request: request)
        search.start { response, error in
            if let response = response {
                results = response.mapItems
            }
        }
    }
}
