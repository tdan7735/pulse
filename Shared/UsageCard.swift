import SwiftUI
struct UsageCard:View {
    let sample:Sample?
    var body:some View {
        VStack(alignment:.leading,spacing:5) {
            Label("Codex",systemImage:"waveform.path.ecg").foregroundStyle(.teal).bold()
            if let sample {
                ForEach(sample.rows,id:\.minutes) { row in
                    HStack {
                        Text(row.minutes == 300 ? "5h" : row.minutes == 10080 ? "Weekly" : "\(row.minutes)m")
                        Spacer()
                        Text("\(row.left)% left").bold()
                    }
                    ProgressView(value:Double(row.left),total:100).tint(row.left < 20 ? .orange : .teal)
                    if let d = row.reset {
                        Text(d < Date() ? "Awaiting refresh" : "Resets " + d.formatted(.dateTime.weekday().hour().minute())).foregroundStyle(.secondary)
                    }
                }
                Text(sample.date,style:.relative).foregroundStyle(.secondary).accessibilityLabel("Time since update")
            } else { Text("Open Pulse to sync") }
        }.font(.caption).monospacedDigit().minimumScaleFactor(0.75)
    }
}
