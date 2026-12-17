import WidgetKit
import SwiftUI
import ActivityKit

@main
struct QilaiWidgetBundle: WidgetBundle {
    var body: some Widget { ReminderLiveActivity() }
}

struct ReminderLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: ReminderAttributes.self) { context in
            HStack(spacing: 12) {
                Image(systemName: "bell.badge").font(.title2)
                VStack(alignment: .leading) {
                    Text(context.state.title).font(.headline)
                    Text("起来一下").font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
                Text(timerInterval: Date()...context.state.endDate, countsDown: true)
                    .font(.title2.bold()).monospacedDigit()
            }
            .padding()
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Label(context.state.title, systemImage: "bell.badge")
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text(timerInterval: Date()...context.state.endDate, countsDown: true)
                        .monospacedDigit()
                }
            } compactLeading: {
                Image(systemName: "bell.badge")
            } compactTrailing: {
                Text(timerInterval: Date()...context.state.endDate, countsDown: true)
                    .monospacedDigit().frame(width: 52)
            } minimal: {
                Image(systemName: "bell.badge")
            }
        }
    }
}
