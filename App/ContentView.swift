import SwiftUI

struct ContentView: View {
    @StateObject private var manager = ReminderManager()
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        NavigationStack {
            List {
                Section {
                    if let next = manager.next, manager.running {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("下一个提醒：\(next.0.title)").foregroundStyle(.secondary)
                            Text(timerInterval: Date()...next.1, countsDown: true)
                                .font(.system(size: 52, weight: .bold, design: .rounded))
                                .monospacedDigit()
                        }
                    } else {
                        Text(manager.dues.isEmpty ? "点开始，三种提醒一起计时" : "已暂停")
                            .font(.title3).foregroundStyle(.secondary)
                    }
                }
                Section {
                    ForEach(manager.reminders) { r in
                        HStack(spacing: 14) {
                            Image(systemName: r.symbol).font(.title2).frame(width: 34)
                            VStack(alignment: .leading) {
                                Text(r.title).font(.headline)
                                Text("每 \(r.minutes) 分钟 · \(r.detail)")
                                    .font(.subheadline).foregroundStyle(.secondary)
                            }
                            Spacer()
                            if let due = manager.dues[r.id], manager.running {
                                Text(timerInterval: Date()...due, countsDown: true)
                                    .monospacedDigit().font(.headline)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
                Section("今天完成") {
                    ForEach(manager.reminders) { r in
                        HStack { Text(r.title); Spacer(); Text("\(manager.counts[r.id] ?? 0) 次").foregroundStyle(.secondary) }
                    }
                }
            }
            .navigationTitle("起来一下")
            .safeAreaInset(edge: .bottom) {
                HStack(spacing: 12) {
                    Button(manager.running ? "暂停" : (manager.dues.isEmpty ? "开始" : "继续")) {
                        manager.running ? manager.pause() : manager.start()
                    }
                    .buttonStyle(.borderedProminent).controlSize(.large)
                    Button("重置") { manager.reset() }
                        .buttonStyle(.bordered).controlSize(.large)
                }
                .padding()
            }
            .onReceive(timer) { _ in manager.tick() }
            .alert("起来一下", isPresented: Binding(
                get: { !manager.alertTitles.isEmpty },
                set: { _ in })) {
                Button("做好了") { manager.done() }
                Button("5 分钟后") { manager.snooze() }
            } message: {
                Text(manager.reminders.filter { manager.alertTitles.contains($0.id) }
                    .map { "\($0.title)：\($0.detail)" }.joined(separator: "\n"))
            }
        }
    }
}
