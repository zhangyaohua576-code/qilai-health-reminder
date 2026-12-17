import ActivityKit
import Foundation

struct ReminderAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        var title: String
        var endDate: Date
    }
    var name: String
}
