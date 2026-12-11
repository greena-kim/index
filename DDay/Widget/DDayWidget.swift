import SwiftUI
import WidgetKit

struct DDayEntry: TimelineEntry {
    let date: Date
    let event: DDayEvent?
}

struct DDayProvider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> DDayEntry {
        DDayEntry(date: .now, event: .sample)
    }

    func snapshot(for configuration: SelectDDayIntent, in context: Context) async -> DDayEntry {
        DDayEntry(date: .now, event: resolve(configuration) ?? .sample)
    }

    func timeline(for configuration: SelectDDayIntent, in context: Context) async -> Timeline<DDayEntry> {
        let event = resolve(configuration)
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)

        // 지금 + 앞으로 7일 자정마다 엔트리를 미리 만들어 둠
        var entries = [DDayEntry(date: .now, event: event)]
        for offset in 1...7 {
            if let midnight = calendar.date(byAdding: .day, value: offset, to: today) {
                entries.append(DDayEntry(date: midnight, event: event))
            }
        }
        return Timeline(entries: entries, policy: .atEnd)
    }

    private func resolve(_ configuration: SelectDDayIntent) -> DDayEvent? {
        if let id = configuration.event?.id, let event = DDayStore.event(id: id) {
            return event
        }
        return DDayStore.load().first
    }
}

struct DDayWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: DDayEntry

    var body: some View {
        if let event = entry.event {
            content(for: event)
        } else {
            emptyView
        }
    }

    @ViewBuilder
    private func content(for event: DDayEvent) -> some View {
        let label = DDayCalculator.label(for: event, now: entry.date)
        let dateText = DDayCalculator.dateText(for: event, now: entry.date)

        switch family {
        case .accessoryInline:
            Text("\(event.emoji) \(event.title) \(label)")

        case .accessoryCircular:
            ZStack {
                AccessoryWidgetBackground()
                VStack(spacing: 0) {
                    Text(event.emoji).font(.caption)
                    Text(label)
                        .font(.system(size: 13, weight: .bold, design: .rounded))
                        .minimumScaleFactor(0.5)
                        .lineLimit(1)
                }
                .padding(4)
            }

        case .accessoryRectangular:
            VStack(alignment: .leading, spacing: 2) {
                Text("\(event.emoji) \(event.title)")
                    .font(.headline)
                    .lineLimit(1)
                Text(label)
                    .font(.system(size: 22, weight: .heavy, design: .rounded))
                    .widgetAccentable()
                Text(dateText)
                    .font(.caption2)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

        case .systemMedium:
            HStack {
                VStack(alignment: .leading, spacing: 6) {
                    Text(event.emoji).font(.system(size: 36))
                    Spacer()
                    Text(event.title)
                        .font(.title3.bold())
                        .lineLimit(2)
                    Text(dateText)
                        .font(.caption)
                        .opacity(0.85)
                }
                Spacer()
                Text(label)
                    .font(.system(size: 48, weight: .heavy, design: .rounded))
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)
            }
            .foregroundStyle(.white)

        default: // systemSmall
            VStack(alignment: .leading, spacing: 4) {
                Text(event.emoji).font(.system(size: 28))
                Spacer()
                Text(event.title)
                    .font(.subheadline.bold())
                    .lineLimit(1)
                Text(label)
                    .font(.system(size: 34, weight: .heavy, design: .rounded))
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)
                Text(dateText)
                    .font(.caption2)
                    .opacity(0.85)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .foregroundStyle(.white)
        }
    }

    private var emptyView: some View {
        VStack(spacing: 6) {
            Image(systemName: "calendar.badge.plus")
                .font(.title2)
            Text("앱에서 디데이를\n추가해 주세요")
                .font(.caption)
                .multilineTextAlignment(.center)
        }
        .foregroundStyle(family.isAccessory ? Color.primary : .white)
    }
}

private extension WidgetFamily {
    var isAccessory: Bool {
        [.accessoryInline, .accessoryCircular, .accessoryRectangular].contains(self)
    }
}

struct DDayWidget: Widget {
    let kind = "DDayWidget"

    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: kind, intent: SelectDDayIntent.self, provider: DDayProvider()) { entry in
            DDayWidgetView(entry: entry)
                .containerBackground(for: .widget) {
                    (entry.event?.theme ?? .night).gradient
                }
        }
        .configurationDisplayName("디데이")
        .description("중요한 날까지 남은 날을 홈 화면과 잠금 화면에서 확인하세요.")
        .supportedFamilies([
            .systemSmall, .systemMedium,
            .accessoryInline, .accessoryCircular, .accessoryRectangular,
        ])
    }
}

@main
struct DDayWidgetBundle: WidgetBundle {
    var body: some Widget {
        DDayWidget()
    }
}

#Preview(as: .systemSmall) {
    DDayWidget()
} timeline: {
    DDayEntry(date: .now, event: .sample)
}

#Preview(as: .systemMedium) {
    DDayWidget()
} timeline: {
    DDayEntry(date: .now, event: DDayEvent(title: "사귄 날", date: .now.addingTimeInterval(-86400 * 99),
                                           emoji: "💖", mode: .countUp, theme: .coral))
}
