import SwiftUI

@main
struct DDayApp: App {
    @State private var model = EventsModel()

    var body: some Scene {
        WindowGroup {
            EventListView()
                .environment(model)
        }
    }
}
