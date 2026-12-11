import AppIntents
import WidgetKit

/// 위젯 편집 화면에서 고를 수 있는 디데이 항목
struct DDayEntity: AppEntity {
    static let typeDisplayRepresentation: TypeDisplayRepresentation = "디데이"
    static let defaultQuery = DDayEntityQuery()

    var id: UUID
    var title: String
    var emoji: String

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "\(emoji) \(title)")
    }

    init(_ event: DDayEvent) {
        id = event.id
        title = event.title
        emoji = event.emoji
    }
}

struct DDayEntityQuery: EntityQuery {
    func entities(for identifiers: [UUID]) async throws -> [DDayEntity] {
        DDayStore.load().filter { identifiers.contains($0.id) }.map(DDayEntity.init)
    }

    func suggestedEntities() async throws -> [DDayEntity] {
        DDayStore.load().map(DDayEntity.init)
    }

    func defaultResult() async -> DDayEntity? {
        DDayStore.load().first.map(DDayEntity.init)
    }
}

struct SelectDDayIntent: WidgetConfigurationIntent {
    static let title: LocalizedStringResource = "디데이 선택"
    static let description = IntentDescription("위젯에 표시할 디데이를 고르세요.")

    @Parameter(title: "디데이")
    var event: DDayEntity?
}
