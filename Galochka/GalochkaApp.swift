import SwiftUI
import SwiftData

@main
struct GalochkaApp: App {
    var body: some Scene {
        WindowGroup {
            TodayView()
        }
        .modelContainer(for: TodoTask.self)   // база SwiftData для задач
    }
}
