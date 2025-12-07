import SwiftUI
import UserNotifications

@main
struct TodoTrainingCampApp: App {

    @StateObject private var store = TaskStore()

    var body: some Scene {
        WindowGroup {
            TaskListView()
                .environmentObject(store)
                .onAppear {
                    NotificationManager.shared.requestPermissionIfNeeded()
                }
        }
    }
}

