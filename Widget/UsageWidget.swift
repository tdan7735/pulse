import SwiftUI
import WidgetKit

struct Entry: TimelineEntry { let date = Date(); let sample = Sample.saved }
struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> Entry { Entry() }
    func getSnapshot(in context: Context, completion: @escaping (Entry) -> Void) { completion(Entry()) }
    func getTimeline(in context: Context, completion: @escaping (Timeline<Entry>) -> Void) {
        completion(Timeline(entries: [Entry()], policy: .after(Date().addingTimeInterval(900))))
    }
}

@main struct UsageWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "PulseUsage", provider: Provider()) { entry in
            UsageCard(sample:entry.sample).containerBackground(.background, for: .widget)
        }
        .configurationDisplayName("Pulse")
        .description("Remaining Codex usage and reset times")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
