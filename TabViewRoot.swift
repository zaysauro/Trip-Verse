//
//  TabViewRoot.swift
//  Trip Verse
//
//  Created by Melissa Ywahashi on 2025/07/23.
//

import SwiftUI

struct TabViewRoot: View {
    var body: some View {
        TabView {
            ExploreView()
                .tabItem {
                    Label("Explore", systemImage: "magnifyingglass")
                }

            TripPlansView()
                .tabItem {
                    Label("Viagens", systemImage: "airplane")
                }

            MapView()
                .tabItem {
                    Label("Mapa", systemImage: "map")
                }

            PassportView()
                .tabItem {
                    Image(systemName: "globe.europe.africa.fill")
                    Text("Passport")
                
                }

            PhotoFeedView()
                .tabItem {
                    Label("Feed", systemImage: "photo.on.rectangle.angled")
                }
        }
    }
}

#Preview {
    TabViewRoot()
        .environmentObject(TripData())
}
