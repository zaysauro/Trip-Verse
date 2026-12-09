//
//  TripData.swift
//  Trip Verse
//
//  Created by Melissa Ywahashi on 2025/07/23.
//

import Foundation
import SwiftUI

@MainActor
class TripData: ObservableObject {
    // MARK: - Published Collections
    @Published var trips: [TripPlan] = []
    @Published var wantCountries: [String] = []
    @Published var posts: [Post] = []
    
    // MARK: - Initialization
    init() {
        // Future: load from disk or server
        trips = []
        wantCountries = []
        posts = []
    }
    
    // MARK: - Trip CRUD
    func addTrip(_ trip: TripPlan) {
        trips.append(trip)
    }
    
    func updateTrip(_ trip: TripPlan) {
        guard let idx = trips.firstIndex(where: { $0.id == trip.id }) else { return }
        trips[idx] = trip
    }
    
    func deleteTrip(_ trip: TripPlan) {
        trips.removeAll { $0.id == trip.id }
    }
    
    // MARK: - Want Countries CRUD
    func addWantCountry(_ country: String) {
        guard !wantCountries.contains(country) else { return }
        wantCountries.append(country)
    }
    
    func removeWantCountry(_ country: String) {
        wantCountries.removeAll { $0 == country }
    }
    
    // MARK: - Posts CRUD
    func addPost(_ post: Post) {
        posts.insert(post, at: 0)
    }
    
    func updatePost(_ post: Post) {
        guard let idx = posts.firstIndex(where: { $0.id == post.id }) else { return }
        posts[idx] = post
    }
    
    func deletePost(_ post: Post) {
        posts.removeAll { $0.id == post.id }
    }
}
