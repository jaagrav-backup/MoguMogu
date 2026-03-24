import SwiftUI
import WidgetKit

// MARK: - Date math helpers
fileprivate extension Date {
    func daysSince(_ earlier: Date, calendar: Calendar = .current) -> Int {
        let start = calendar.startOfDay(for: earlier)
        let end = calendar.startOfDay(for: self)
        let comps = calendar.dateComponents([.day], from: start, to: end)
        return max(0, comps.day ?? 0)
    }

    func nextAnniversary(from startDate: Date, calendar: Calendar = .current) -> Date {
        let comps = calendar.dateComponents([.year, .month, .day], from: startDate)
        let now = Date()
        var nextYear = calendar.component(.year, from: now)
        var anniversary = calendar.date(from: DateComponents(year: nextYear, month: comps.month, day: comps.day))!
        if anniversary < calendar.startOfDay(for: now) {
            nextYear += 1
            anniversary = calendar.date(from: DateComponents(year: nextYear, month: comps.month, day: comps.day))!
        }
        return anniversary
    }

    func daysUntil(_ future: Date, calendar: Calendar = .current) -> Int {
        let start = calendar.startOfDay(for: self)
        let end = calendar.startOfDay(for: future)
        let comps = calendar.dateComponents([.day], from: start, to: end)
        return max(0, comps.day ?? 0)
    }
}

// MARK: - Entry
struct DaysEntry: TimelineEntry {
    let date: Date
    let firstDate: Date
}

// MARK: - Provider
struct DaysProvider: TimelineProvider {
    func placeholder(in context: Context) -> DaysEntry {
        DaysEntry(date: .now, firstDate: fallbackDate())
    }

    func getSnapshot(in context: Context, completion: @escaping (DaysEntry) -> Void) {
        completion(DaysEntry(date: .now, firstDate: UserDetails.loadFirstDate() ?? fallbackDate()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<DaysEntry>) -> Void) {
        let first = UserDetails.loadFirstDate() ?? fallbackDate()
        let now = Date()
        // Refresh just after midnight
        let nextReload = Calendar.current.nextDate(
            after: now,
            matching: DateComponents(hour: 0, minute: 5),
            matchingPolicy: .nextTimePreservingSmallerComponents
        ) ?? now.addingTimeInterval(60 * 60 * 6)
        let entry = DaysEntry(date: now, firstDate: first)
        completion(Timeline(entries: [entry], policy: .after(nextReload)))
    }

    private func fallbackDate() -> Date {
        // A cute default: one year ago from today
        Calendar.current.date(byAdding: .year, value: -1, to: Date()) ?? Date()
    }
}

// MARK: - Cute styles
fileprivate struct HeartBadge: View {
    let emoji: String
    var body: some View {
        ZStack {
            Circle()
                .fill(LinearGradient(colors: [.pink.opacity(0.8), .purple.opacity(0.7)], startPoint: .topLeading, endPoint: .bottomTrailing))
            Circle().strokeBorder(.white.opacity(0.25), lineWidth: 2)
            Text(emoji).font(.system(size: 20))
        }
        .shadow(color: .pink.opacity(0.25), radius: 6, x: 0, y: 3)
    }
}

fileprivate struct CuteBackground: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(
                ZStack {
                    LinearGradient(colors: [.pink.opacity(0.2), .teal.opacity(0.2)], startPoint: .topLeading, endPoint: .bottomTrailing)
                    RoundedRectangle(cornerRadius: 16).fill(.ultraThinMaterial)
                }
            )
    }
}

fileprivate extension View {
    func cuteCard() -> some View { modifier(CuteBackground()) }
}

// MARK: - Small widget views
struct DaysSinceSmallView: View {
    let firstDate: Date

    var body: some View {
        let days = Date().daysSince(firstDate)
        ZStack(alignment: .topLeading) {
            HeartBadge(emoji: "💖")
                .frame(width: 42, height: 42)
                .offset(x: -6, y: -6)
                .opacity(0.9)
            VStack(alignment: .leading, spacing: 2) {
                Text("Since our first date")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text("\(days)")
                        .font(.system(size: 34, weight: .bold, design: .rounded))
                        .foregroundStyle(.pink)
                    Text("days")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(.secondary)
                }
                Text(firstDate, style: .date)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .contentShape(Rectangle())
    }
}

struct DaysUntilSmallView: View {
    let firstDate: Date
    var body: some View {
        let next = Date().nextAnniversary(from: firstDate)
        let days = Date().daysUntil(next)
        ZStack(alignment: .topTrailing) {
            HeartBadge(emoji: "🎀")
                .frame(width: 42, height: 42)
                .offset(x: 6, y: -6)
                .opacity(0.9)
            VStack(alignment: .leading, spacing: 2) {
                Text("Until next anniversary")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text("\(days)")
                        .font(.system(size: 34, weight: .bold, design: .rounded))
                        .foregroundStyle(.purple)
                    Text("days")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(.secondary)
                }
                Text(next, style: .date)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .contentShape(Rectangle())
    }
}

// MARK: - Widgets
struct DaysSinceFirstDateWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "DaysSinceFirstDateWidget", provider: DaysProvider()) { entry in
            DaysSinceSmallView(firstDate: entry.firstDate)
                .containerBackground(for: .widget) {
                    LinearGradient(
                        colors: [.pink.opacity(0.2), .teal.opacity(0.2)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                }
        }
        .configurationDisplayName("Days Since First Date")
        .description("Count the days since your first date 💞")
        .supportedFamilies([.systemSmall])
    }
}

struct DaysUntilAnniversaryWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "DaysUntilAnniversaryWidget", provider: DaysProvider()) { entry in
            DaysUntilSmallView(firstDate: entry.firstDate)
                .containerBackground(for: .widget) {
                    LinearGradient(
                        colors: [.pink.opacity(0.2), .teal.opacity(0.2)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                }
        }
        .configurationDisplayName("Days Until Anniversary")
        .description("See how many days are left 🎉")
        .supportedFamilies([.systemSmall])
    }
}

#Preview("Since First Date", as: .systemSmall) {
    DaysSinceFirstDateWidget()
} timeline: {
    DaysEntry(date: .now, firstDate: Calendar.current.date(byAdding: .day, value: -123, to: .now)!)
}

#Preview("Until Anniversary", as: .systemSmall) {
    DaysUntilAnniversaryWidget()
} timeline: {
    DaysEntry(date: .now, firstDate: Calendar.current.date(byAdding: .year, value: -1, to: .now)!)
}
