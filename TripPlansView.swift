//
//  TripPlansView.swift
//  Trip Verse
//
//  Created by Melissa Ywahashi on 2025/07/23.
//

import SwiftUI

struct TripPlansView: View {
    @EnvironmentObject var tripData: TripData
    @State private var showingAddTrip = false

    private func binding(for trip: TripPlan) -> Binding<TripPlan> {
        guard let idx = tripData.trips.firstIndex(where: { $0.id == trip.id }) else {
            fatalError("Viagem não encontrada")
        }
        return $tripData.trips[idx]
    }

    var body: some View {
        NavigationStack {
            List {
                if tripData.trips.isEmpty {
                    Text("Nenhuma viagem planejada ainda.")
                        .foregroundColor(.secondary)
                } else {
                    ForEach(tripData.trips) { trip in
                        NavigationLink(destination: TripDetailView(tripData: tripData, trip: binding(for: trip))) {
                            VStack(alignment: .leading) {
                                Text(trip.title)
                                    .font(.headline)
                                Text(trip.destination)
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                    .onDelete { indexSet in
                        indexSet.forEach { index in
                            let trip = tripData.trips[index]
                            tripData.deleteTrip(trip)
                        }
                    }
                }
            }
            .navigationTitle("Viagens")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingAddTrip = true
                    } label: {
                        Image(systemName: "plus")
                    }
                    .accessibilityLabel("Adicionar nova viagem")
                }
            }
            .sheet(isPresented: $showingAddTrip) {
                AddTripView()
                    .environmentObject(tripData)
            }
        }
    }

    //#Preview {
    //    TripPlansView()
    //        .environmentObject(TripData())
    //
}
