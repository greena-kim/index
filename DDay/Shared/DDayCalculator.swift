import Foundation

enum DDayCalculator {
    /// 반복 일정이면 오늘 이후(오늘 포함) 가장 가까운 날짜, 아니면 원래 날짜
    static func targetDate(for event: DDayEvent, now: Date = .now, calendar: Calendar = .current) -> Date {
        guard event.repeatsYearly, event.mode == .countdown else { return event.date }
        let today = calendar.startOfDay(for: now)
        let md = calendar.dateComponents([.month, .day], from: event.date)
        // 오늘 00:00 직전부터 찾으면 오늘이 해당일일 때 오늘이 나옴. 2/29는 .nextTime 정책으로 3/1 처리
        return calendar.nextDate(after: today.addingTimeInterval(-1),
                                 matching: md,
                                 matchingPolicy: .nextTime) ?? event.date
    }

    /// 오늘 기준 목표일까지 남은 일수 (양수: 미래, 0: 당일, 음수: 지남)
    static func daysUntil(_ target: Date, now: Date = .now, calendar: Calendar = .current) -> Int {
        let from = calendar.startOfDay(for: now)
        let to = calendar.startOfDay(for: target)
        return calendar.dateComponents([.day], from: from, to: to).day ?? 0
    }

    /// "D-12", "D-Day", "D+3", "100일"
    static func label(for event: DDayEvent, now: Date = .now, calendar: Calendar = .current) -> String {
        let diff = daysUntil(targetDate(for: event, now: now, calendar: calendar), now: now, calendar: calendar)
        switch event.mode {
        case .countdown:
            if diff > 0 { return "D-\(diff)" }
            if diff == 0 { return "D-Day" }
            return "D+\(-diff)"
        case .countUp:
            if diff > 0 { return "D-\(diff)" }
            return "\(-diff + 1)일"
        }
    }

    /// "2027. 1. 1. (금)"
    static func dateText(for event: DDayEvent, now: Date = .now, calendar: Calendar = .current) -> String {
        let target = targetDate(for: event, now: now, calendar: calendar)
        return target.formatted(.dateTime.year().month().day().weekday(.abbreviated).locale(Locale(identifier: "ko_KR")))
    }
}
