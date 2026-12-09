
import SwiftUI
import MapKit

struct Pin: Identifiable, Hashable, Equatable {
    let country: String
    let coordinate: CLLocationCoordinate2D
    var id: String { country }

    static func == (lhs: Pin, rhs: Pin) -> Bool {
        lhs.country == rhs.country &&
        lhs.coordinate.latitude == rhs.coordinate.latitude &&
        lhs.coordinate.longitude == rhs.coordinate.longitude
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(country)
        hasher.combine(coordinate.latitude)
        hasher.combine(coordinate.longitude)
    }
}


struct PassportView: View {
    @EnvironmentObject var tripData: TripData
    @State private var selectedTab = 0
    @State private var newWantCountry = ""
    @State private var newVisitedCountry = ""
    @State private var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 20.0, longitude: 0.0),
        span: MKCoordinateSpan(latitudeDelta: 90, longitudeDelta: 180)
    )
    @State private var visited: [String] = []
    
    // Para manter lista de países visitados manualmente (mock)
    var visitedCountries: [String] {
        Array(Set(visited + tripData.trips.map { $0.destination })).sorted()
    }
    
    // Coordenadas dos países visitados
    var visitedPins: [Pin] {
        visitedCountries.compactMap { country in
            let normalized = normalizarNome(country)
            if let coord = countryCoordinates[normalized] {
                return Pin(country: country, coordinate: coord)
            }
            return nil
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                VStack(alignment: .leading) {
                    Text("Passport")
                        .font(.largeTitle).bold()
                        .foregroundColor(.primary)
                    Text("Seus destinos e progresso")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                Spacer()
            }
            .padding(.horizontal)
            .padding(.top)

            // Mapa ilustrativo com pins dos países visitados
            RoundedRectangle(cornerRadius: 18)
                .fill(LinearGradient(
                    gradient: Gradient(colors: [Color.blue.opacity(0.13), Color.purple.opacity(0.13)]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing))
                .overlay(
                    MapRepresentable(region: $region, annotations: visitedPins.map { $0.coordinate })
                        .cornerRadius(16)
                )
                .frame(height: 200)
                .padding(.horizontal)

            // Stats bonitinho
            HStack {
                statBox(title: "\(visitedCountries.count) / 195", subtitle: "Países Visitados", color: .green)
                Spacer()
                statBox(title: "\(tripData.wantCountries.count)", subtitle: "Desejos", color: .purple)
            }
            .padding(.horizontal)
            .padding(.top, 8)

            // Tab picker estilizado
            Picker("Tabs", selection: $selectedTab) {
                Text("Visitados").tag(0)
                Text("Quero ir").tag(1)
            }
            .pickerStyle(SegmentedPickerStyle())
            .padding(.horizontal)
            .padding(.top, 8)

            // Tab content com gradiente leve
            ZStack {
                RoundedRectangle(cornerRadius: 20)
                    .fill(LinearGradient(gradient: Gradient(colors: [Color.white.opacity(0.7), Color(.systemGray6)]), startPoint: .top, endPoint: .bottom))
                    .shadow(color: .gray.opacity(0.11), radius: 3, x: 0, y: 2)

                if selectedTab == 0 {
                    VStack {
                        HStack {
                            TextField("Adicionar país visitado", text: $newVisitedCountry)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                                .autocapitalization(.words)
                            Button {
                                let trimmed = newVisitedCountry.trimmingCharacters(in: .whitespacesAndNewlines)
                                if !trimmed.isEmpty && !visitedCountries.contains(trimmed) {
                                    visited.append(trimmed)
                                    newVisitedCountry = ""
                                }
                            } label: {
                                Image(systemName: "plus.circle.fill")
                                    .foregroundColor(.green)
                                    .font(.title3)
                            }
                            .disabled(newVisitedCountry.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                        }
                        .padding(.horizontal)
                        
                        List {
                            if visitedCountries.isEmpty {
                                Text("Nenhum país visitado.")
                                    .italic()
                                    .foregroundColor(.secondary)
                            } else {
                                ForEach(visitedCountries, id: \.self) { country in
                                    Label(country, systemImage: "checkmark.seal.fill")
                                        .foregroundColor(.green)
                                }
                                .onDelete { indices in
                                    for index in indices {
                                        let country = visitedCountries[index]
                                        visited.removeAll(where: { $0 == country })
                                    }
                                }
                            }
                        }
                        .listStyle(.plain)
                        .background(Color.clear)
                    }
                } else {
                    VStack {
                        HStack {
                            TextField("Adicionar país desejado", text: $newWantCountry)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                                .autocapitalization(.words)
                            Button {
                                let trimmed = newWantCountry.trimmingCharacters(in: .whitespacesAndNewlines)
                                if !trimmed.isEmpty {
                                    tripData.addWantCountry(trimmed)
                                    newWantCountry = ""
                                }
                            } label: {
                                Image(systemName: "plus.circle.fill")
                                    .foregroundColor(.purple)
                                    .font(.title3)
                            }
                            .disabled(newWantCountry.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                        }
                        .padding(.horizontal)

                        List {
                            if tripData.wantCountries.isEmpty {
                                Text("Nenhum destino adicionado.")
                                    .italic()
                                    .foregroundColor(.secondary)
                            } else {
                                ForEach(tripData.wantCountries, id: \.self) { country in
                                    Label(country, systemImage: "star.fill")
                                        .foregroundColor(.purple)
                                }
                                .onDelete { indices in
                                    indices.forEach { index in
                                        let country = tripData.wantCountries[index]
                                        tripData.removeWantCountry(country)
                                    }
                                }
                            }
                        }
                        .listStyle(.plain)
                        .background(Color.clear)
                    }
                }
            }
            .padding()
            .frame(maxWidth: .infinity, maxHeight: 290)
        }
        .appBackground() // gradiente global
        .navigationTitle("Passport")
        .navigationBarTitleDisplayMode(.inline)
    }

    // Pequeno componente para os cards de estatística
    func statBox(title: String, subtitle: String, color: Color) -> some View {
        VStack {
            Text(title)
                .font(.title2)
                .bold()
                .foregroundColor(color)
            Text(subtitle)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(width: 120, height: 55)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.95))
                .shadow(color: color.opacity(0.12), radius: 4, x: 0, y: 2)
        )
    }
}

#Preview {
    PassportView()
        .environmentObject(TripData())
}
