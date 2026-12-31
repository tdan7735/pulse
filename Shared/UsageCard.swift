import SwiftUI

struct UsageCard: View {
    let sample: Sample?
    var menu = false

    var body: some View {
        GeometryReader { proxy in
            content(compact: !menu && proxy.size.width < 210)
        }
        .frame(height: menu ? (sample == nil ? 90 : 198) : nil)
    }

    private func content(compact: Bool) -> some View {
        VStack(alignment: .leading, spacing: menu ? 12 : 5) {
            HStack(spacing: 6) {
                Image(systemName: "waveform.path.ecg").foregroundStyle(.red)
                Text("Codex").bold()
                Spacer(minLength: 0)
                if !compact, let sample {
                    Text("Updated \(sample.date, style: .time)")
                        .font(.system(size: menu ? 13 : 12)).foregroundStyle(.secondary)
                }
            }.font(.system(size: menu ? 17 : 14, design: .rounded))
            if let sample {
                if menu || compact {
                    ForEach(sample.rows, id: \.minutes) { row in
                        gauge(row, compact: compact)
                    }
                } else {
                    HStack(spacing: 18) {
                        ForEach(sample.rows, id: \.minutes) { row in
                            gauge(row, compact: false)
                        }
                    }
                }
            } else {
                Text(menu ? "Waiting for Codex usage. Try Refresh." : "Open Pulse to sync.")
                    .font(.system(size: menu ? 14 : 13))
            }
        }.frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
    }

    private func gauge(_ row: Reading, compact: Bool) -> some View {
        let title = row.minutes == 300 ? "5 hours" : row.minutes == 10080 ? "Weekly" : "\(row.minutes)m"
        let ink: Color = row.left < 20 ? .orange : .teal
        return VStack(alignment: .leading, spacing: menu ? 4 : 3) {
            let label = Text(title).font(.system(size: menu ? 15 : 13, weight: .medium))
            let value = Text("\(row.left)%").font(.system(size: menu ? 21 : compact ? 16 : 20, weight: .bold, design: .rounded)) + Text(" left").font(.system(size: menu ? 14 : 12))
            if menu || compact {
                HStack(alignment: .firstTextBaseline, spacing: 2) { label; Spacer(minLength: 0); value }
            } else { label; value }
            ProgressView(value: Double(row.left), total: 100).tint(ink).controlSize(.regular)
            if let reset = row.reset {
                Text(reset < Date() ? "Awaiting refresh" : "Resets " + reset.formatted(.dateTime.weekday().hour().minute()))
                    .font(.system(size: menu ? 13 : 12)).foregroundStyle(.secondary)
            }
        }.monospacedDigit().lineLimit(1).accessibilityElement(children: .combine)
    }
}