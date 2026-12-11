import SwiftUI
import Observation

@Observable
final class EventsModel {
    var events: [DDayEvent] = DDayStore.load()

    func upsert(_ event: DDayEvent) {
        if let i = events.firstIndex(where: { $0.id == event.id }) {
            events[i] = event
        } else {
            events.append(event)
        }
        persist()
    }

    func delete(at offsets: IndexSet) {
        events.remove(atOffsets: offsets)
        persist()
    }

    func move(from source: IndexSet, to destination: Int) {
        events.move(fromOffsets: source, toOffset: destination)
        persist()
    }

    private func persist() {
        DDayStore.save(events)
    }
}
