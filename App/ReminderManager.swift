import Foundation
import UserNotifications
import ActivityKit

struct Reminder: Identifiable {
    let id: String
    let title: String
    let detail: String
    let minutes: Int
    let symbol: String
}

@MainActor
final class ReminderManager: ObservableObject {
    let reminders = [
        Reminder(id: "eye", title: "远眺远方", detail: "看 6 米外的地方，至少 20 秒", minutes: 20, symbol: "eye"),
        Reminder(id: "move", title: "站起来活动肩颈", detail: "耸肩、绕肩、转头，约 1 分钟", minutes: 45, symbol: "figure.stand"),
        Reminder(id: "water", title: "喝一杯水", detail: "约 200 毫升，慢慢喝", minutes: 60, symbol: "drop")
    ]

    @Published var running = false
    @Published var dues: [String: Date] = [:]
    @Published var now = Date()
    @Published var alertTitles: [String] = []
    @Published var counts: [String: Int] = [:]

    private var activity: Activity<ReminderAttributes>?
    private var pausedAt: Date?
    private var countsDay: String

    init() {
        let today = Self.dayKey(Date())
        countsDay = today
        let defaults = UserDefaults.standard
        if defaults.string(forKey: "countsDay") == today,
           let saved = defaults.dictionary(forKey: "counts") as? [String: Int] {
            counts = saved
        }
    }

    private static func dayKey(_ date: Date) -> String {
        let f = DateFormatter()
        f.calendar = Calendar(identifier: .gregorian)
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "yyyy-MM-dd"
        return f.string(from: date)
    }

    private func rollCountsIfNewDay() {
        let today = Self.dayKey(Date())
        guard today != countsDay else { return }
        countsDay = today
        counts = [:]
        saveCounts()
    }

    private func saveCounts() {
        let defaults = UserDefaults.standard
        defaults.set(countsDay, forKey: "countsDay")
        defaults.set(counts, forKey: "counts")
    }

    var next: (Reminder, Date)? {
        reminders.compactMap { r in dues[r.id].map { (r, $0) } }.min { $0.1 < $1.1 }
    }

    func start() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in }
        let base = Date()
        // Resume after a pause: shift every due time by how long we were
        // paused, so a long pause does not fire all reminders at once.
        if let pausedAt {
            let shift = base.timeIntervalSince(pausedAt)
            for (id, due) in dues { dues[id] = due.addingTimeInterval(shift) }
            self.pausedAt = nil
        }
        for r in reminders where dues[r.id] == nil {
            dues[r.id] = base.addingTimeInterval(TimeInterval(r.minutes * 60))
        }
        running = true
        scheduleNotifications()
        updateLiveActivity()
    }

    func pause() {
        if running { pausedAt = Date() }
        running = false
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        endLiveActivity()
    }

    func reset() {
        pause()
        pausedAt = nil
        dues = [:]
        alertTitles = []
    }

    func tick() {
        now = Date()
        rollCountsIfNewDay()
        guard running else { return }
        let hit = reminders.filter { (dues[$0.id] ?? .distantFuture) <= now }
        if !hit.isEmpty && alertTitles.isEmpty {
            alertTitles = hit.map(\.id)
        }
    }

    func done() {
        rollCountsIfNewDay()
        for id in alertTitles {
            counts[id, default: 0] += 1
            if let r = reminders.first(where: { $0.id == id }) {
                dues[id] = Date().addingTimeInterval(TimeInterval(r.minutes * 60))
            }
        }
        alertTitles = []
        scheduleNotifications()
        updateLiveActivity()
    }

    func snooze() {
        for id in alertTitles { dues[id] = Date().addingTimeInterval(5 * 60) }
        alertTitles = []
        scheduleNotifications()
        updateLiveActivity()
    }

    private func scheduleNotifications() {
        let center = UNUserNotificationCenter.current()
        center.removeAllPendingNotificationRequests()
        // Merge reminders due within the same minute into one notification.
        var groups: [[Reminder]] = []
        for r in reminders.sorted(by: { (dues[$0.id] ?? .distantFuture) < (dues[$1.id] ?? .distantFuture) }) {
            guard let due = dues[r.id] else { continue }
            if let first = groups.last?.first, let firstDue = dues[first.id],
               abs(due.timeIntervalSince(firstDue)) < 60 {
                groups[groups.count - 1].append(r)
            } else {
                groups.append([r])
            }
        }
        for group in groups {
            guard let due = group.compactMap({ dues[$0.id] }).min() else { continue }
            let interval = due.timeIntervalSinceNow
            guard interval > 1 else { continue }
            let content = UNMutableNotificationContent()
            content.title = "起来一下"
            content.body = group.map { "\($0.title)：\($0.detail)" }.joined(separator: "；")
            content.sound = .default
            let trigger = UNTimeIntervalNotificationTrigger(timeInterval: interval, repeats: false)
            let request = UNNotificationRequest(identifier: group.map(\.id).joined(separator: "-"),
                                                content: content, trigger: trigger)
            center.add(request)
        }
    }

    private func updateLiveActivity() {
        guard ActivityAuthorizationInfo().areActivitiesEnabled, let next else { return }
        let state = ReminderAttributes.ContentState(title: next.0.title, endDate: next.1)
        if let activity {
            Task { await activity.update(ActivityContent(state: state, staleDate: next.1)) }
        } else {
            activity = try? Activity.request(
                attributes: ReminderAttributes(name: "起来一下"),
                content: ActivityContent(state: state, staleDate: next.1),
                pushType: nil)
        }
    }

    private func endLiveActivity() {
        guard let activity else { return }
        Task { await activity.end(nil, dismissalPolicy: .immediate) }
        self.activity = nil
    }
}
