import Foundation

struct TripModelo: Identifiable, Codable, Equatable {
    var id = UUID()
    var title: String
    var startDate: Date
    var endDate: Date
    var dayPlans: [DayPlan] = []
}
