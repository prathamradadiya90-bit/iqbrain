import WidgetKit
import SwiftUI

struct KnowIQWidgetEntry: TimelineEntry {
    let date: Date
    let streakDays: Int
    let doneToday: Bool
}

struct KnowIQWidgetProvider: TimelineProvider {
    private let suiteName = "group.com.knowiq.knowiqApp"

    func placeholder(in context: Context) -> KnowIQWidgetEntry {
        KnowIQWidgetEntry(date: Date(), streakDays: 7, doneToday: false)
    }

    func getSnapshot(in context: Context, completion: @escaping (KnowIQWidgetEntry) -> Void) {
        completion(loadEntry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<KnowIQWidgetEntry>) -> Void) {
        let entry = loadEntry()
        let nextRefresh = Calendar.current.date(byAdding: .hour, value: 1, to: Date()) ?? Date()
        completion(Timeline(entries: [entry], policy: .after(nextRefresh)))
    }

    private func loadEntry() -> KnowIQWidgetEntry {
        let shared = UserDefaults(suiteName: suiteName)
        let streak = shared?.integer(forKey: "streak_days") ?? 0
        let done = shared?.bool(forKey: "done_today") ?? false
        return KnowIQWidgetEntry(date: Date(), streakDays: streak, doneToday: done)
    }
}

struct KnowIQWidgetView: View {
    var entry: KnowIQWidgetProvider.Entry

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("KnowIQ?")
                .font(.caption.bold())
                .foregroundColor(.secondary)
            Text("\(entry.streakDays) day streak")
                .font(.headline.bold())
            Text(entry.doneToday ? "Done for today" : "Today's 2-min task ready")
                .font(.caption)
                .foregroundColor(entry.doneToday ? .teal : .indigo)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .padding()
        .containerBackground(.fill.tertiary, for: .widget)
    }
}

@main
struct KnowIQWidget: Widget {
    let kind: String = "KnowIQWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: KnowIQWidgetProvider()) { entry in
            KnowIQWidgetView(entry: entry)
        }
        .configurationDisplayName("KnowIQ? Daily Streak")
        .description("Glanceable streak counter and today's 2-minute cognitive task status. Zero ads.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
