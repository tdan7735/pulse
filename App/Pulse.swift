import SwiftUI
import WidgetKit

#if SPIKE
    @main struct Pulse: App { var body: some Scene { WindowGroup { Snapshot() } } }
#else
    @MainActor final class Monitor: ObservableObject {
        @Published var sample = Sample.saved
        @Published var status = ""
        var busy = false
        init() {
            Task {
                while true {
                    await refresh()
                    try? await Task.sleep(for: .seconds(900))
                }
            }
        }
        func refresh() async {
            guard !busy else { return }
            busy = true
            status = "Refreshing…"
            defer { busy = false }
            do {
                let next = try await Task.detached { try Codex.fetch() }.value
                sample = next
                try JSONEncoder().encode(next).write(to: Sample.file, options: .atomic)
                WidgetCenter.shared.reloadAllTimelines()
                status = ""
            } catch { status = "Refresh or cache failed · Check Codex login" }
        }
    }
    @main struct Pulse: App {
        @ObservedObject var monitor = Monitor()
        var body: some Scene {
            MenuBarExtra("Pulse", systemImage: "waveform.path.ecg") {
                VStack {
                    UsageCard(sample: monitor.sample, menu: true)
                    if !monitor.status.isEmpty { Text(monitor.status).font(.system(size: 13)) }
                    Divider()
                    HStack {
                        Button("Refresh") { Task { await monitor.refresh() } }
                        Spacer()
                        Button("Quit Pulse") { NSApp.terminate(nil) }
                    }
                }.font(.system(size: 13)).controlSize(.regular).padding(16).frame(width: 330)
            }.menuBarExtraStyle(.window)
        }
    }
#endif