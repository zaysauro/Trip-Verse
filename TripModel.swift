import Foundation
import MapKit

struct TripModel: Identifiable, Codable, Equatable {
    var id = UUID()
    var title: String
    var destination: String?
    var startDate: Date
    var endDate: Date
    var locations: [MyCoordinate]

    init(title: String = "", destination: String? = nil, startDate: Date = Date(), endDate: Date = Date(), locations: [MyCoordinate] = []) {
        self.title = title
        self.destination = destination
        self.startDate = startDate
        self.endDate = endDate
        self.locations = locations
    }
}

struct MyCoordinate: Codable, Equatable, Hashable {
    var latitude: Double
    var longitude: Double
    
    init(_ coordinate: CLLocationCoordinate2D) {
        self.latitude = coordinate.latitude
        self.longitude = coordinate.longitude
    }
    
    var clLocation: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}
