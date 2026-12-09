//
//  ContentView.swift
//  Trip Verse
//
//  Created by Melissa Ywahashi on 2025/07/23.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var tripData = TripData()
    
    var body: some View {
        TabViewRoot()
            .environmentObject(tripData)
    }
}

#Preview {
    ContentView()
        .environmentObject(TripData())
}
