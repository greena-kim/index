import Foundation
import WidgetKit

/// 앱과 위젯이 App Group UserDefaults로 디데이 목록을 공유
enum DDayStore {
    /// project.yml / entitlements의 App Group ID와 같아야 함
    static let appGroupID = "group.com.example.dday"
    private static let key = "events.v1"

    private static var defaults: UserDefaults {
        UserDefaults(suiteName: appGroupID) ?? .standard
    }

    static func load() -> [DDayEvent] {
        guard let data = defaults.data(forKey: key),
              let events = try? JSONDecoder().decode([DDayEvent].self, from: data)
        else { return [] }
        return events
    }

    static func save(_ events: [DDayEvent]) {
        guard let data = try? JSONEncoder().encode(events) else { return }
        defaults.set(data, forKey: key)
        WidgetCenter.shared.reloadAllTimelines()
    }

    static func event(id: UUID) -> DDayEvent? {
        load().first { $0.id == id }
    }
}
