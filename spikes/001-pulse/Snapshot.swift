import SwiftUI
struct Snapshot: View {
    let rows = CommandLine.arguments.dropFirst().compactMap { line -> String? in
        let a = line.split(separator: " ")
        guard a.count == 3, let used = Int32(a[1]), let timestamp = Double(a[2]) else { return nil }
        let left = pulse_remaining(used)
        guard left >= 0 else { return nil }
        let name = a[0] == "300" ? "5 hours" : a[0] == "10080" ? "Weekly" : "\(a[0]) min"
        let reset = timestamp > 0 ? Date(timeIntervalSince1970: timestamp).formatted() : "unknown"
        return "\(name) · \(left)% remaining\nResets: \(reset)"
    }
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Label("Pulse · Codex snapshot", systemImage: "waveform.path.ecg").foregroundStyle(.teal)
            if rows.isEmpty { Text("No data") }
            ForEach(rows, id: \.self) { Text($0) }
        }.onAppear { NSLog("Pulse snapshot: %@", rows.joined(separator: "; ")) }
    }
}
