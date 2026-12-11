import SwiftUI

/// 디데이 표시 방식
enum DDayMode: String, Codable, CaseIterable, Identifiable {
    /// 목표일까지 D-N, 지나면 D+N
    case countdown
    /// 시작일을 1일로 세는 기념일 (예: 사귄 지 100일)
    case countUp

    var id: String { rawValue }
    var title: String {
        switch self {
        case .countdown: "디데이 (D-N)"
        case .countUp: "기념일 (N일째)"
        }
    }
}

enum DDayTheme: String, Codable, CaseIterable, Identifiable {
    case coral, sky, mint, lavender, lemon, night

    var id: String { rawValue }

    var colors: [Color] {
        switch self {
        case .coral:    [Color(red: 1.00, green: 0.55, blue: 0.47), Color(red: 1.00, green: 0.38, blue: 0.48)]
        case .sky:      [Color(red: 0.42, green: 0.73, blue: 1.00), Color(red: 0.29, green: 0.47, blue: 0.98)]
        case .mint:     [Color(red: 0.40, green: 0.87, blue: 0.70), Color(red: 0.16, green: 0.67, blue: 0.62)]
        case .lavender: [Color(red: 0.74, green: 0.60, blue: 1.00), Color(red: 0.53, green: 0.38, blue: 0.93)]
        case .lemon:    [Color(red: 1.00, green: 0.85, blue: 0.35), Color(red: 1.00, green: 0.64, blue: 0.24)]
        case .night:    [Color(red: 0.22, green: 0.24, blue: 0.32), Color(red: 0.08, green: 0.09, blue: 0.14)]
        }
    }

    var gradient: LinearGradient {
        LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
    }
}

struct DDayEvent: Codable, Identifiable, Hashable {
    var id: UUID = UUID()
    var title: String
    var date: Date
    var emoji: String = "📅"
    var mode: DDayMode = .countdown
    /// 매년 반복 (생일 등). countdown 모드에서만 의미 있음
    var repeatsYearly: Bool = false
    var theme: DDayTheme = .coral

    static let sample = DDayEvent(
        title: "새해",
        date: Calendar.current.date(from: DateComponents(year: 2027, month: 1, day: 1)) ?? .now,
        emoji: "🎉",
        theme: .lavender
    )
}
