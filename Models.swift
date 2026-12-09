// Models.swift
import Foundation

struct TripPlan: Identifiable, Codable, Equatable {
    var id = UUID()
    var title: String
    var destination: String
    var startDate: Date
    var endDate: Date
    var dayPlans: [DayPlan] = []
}

struct DayPlan: Identifiable, Codable, Equatable {
    var id = UUID()
    var date: Date
    var events: [Event] = []
}

struct Event: Identifiable, Codable, Equatable, Hashable {
    var id = UUID()
    var title: String
    var description: String
    var time: Date
    var locationName: String?
    var latitude: Double?
    var longitude: Double?
    var notes: String?
}
