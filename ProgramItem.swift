import Foundation

struct ProgramItem: Identifiable, Codable {
    var id = UUID()
    var title: String
    var description: String
    var date: Date
    var location: String

    init(title: String = "", description: String = "", date: Date = Date(), location: String = "") {
        self.title = title
        self.description = description
        self.date = date
        self.location = location
    }
}
