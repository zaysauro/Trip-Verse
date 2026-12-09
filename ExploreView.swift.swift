//
//  ExploreView.swift.swift
//  Trip Verse
//
//  Created by Melissa Ywahashi on 2025/07/23.
//


//
//  ExploreView.swift
//  Trip Verse
//
//  Created by Melissa Ywahashi on 2025/07/23.
//

import SwiftUI

struct ExploreView: View {
    @State private var searchText = ""
    private let continents = ["Europe", "Asia", "Africa", "North America", "South America", "Oceania"]

    private var filteredContinents: [String] {
        continents.filter { searchText.isEmpty || $0.localizedCaseInsensitiveContains(searchText) }
    }

    var body: some View {
        NavigationView {
            VStack {
                TextField("Explore a country...", text: $searchText)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .padding(.horizontal)
                    .accessibilityLabel("Campo de busca de continente")

                List(filteredContinents, id: \.self) { continent in
                    NavigationLink(destination: Text("Detalhes de \(continent)")) {
                        Text(continent)
                    }
                }
                .listStyle(PlainListStyle())
            }
            .navigationTitle("Explore")
        }
    }
}

#Preview {
    ExploreView()
        .environmentObject(TripData())
}
