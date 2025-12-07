//
//  NotificationManager.swift
//  TodoTrainingCamp
//
//  Created by Margarita Bezotvetnykh on 07.12.2025.
//


import Foundation
import UserNotifications

final class NotificationManager: NSObject {

    static let shared = NotificationManager()

    private override init() {
        super.init()
    }

    // Запросить разрешение, если его ещё не запрашивали
    func requestPermissionIfNeeded() {
        let center = UNUserNotificationCenter.current()
        center.getNotificationSettings { settings in
            switch settings.authorizationStatus {
            case .notDetermined:
                center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
                    if let error = error {
                        print("Notification permission error: \(error)")
                    } else {
                        print("Notification permission granted: \(granted)")
                    }
                }
            default:
                break
            }
        }
    }

    // Запланировать уведомление за 30 минут до дедлайна
    func scheduleNotification(for task: TaskItem) {
        let center = UNUserNotificationCenter.current()

        let triggerDate = task.deadline.addingTimeInterval(-30 * 60)

        // Если дедлайн меньше чем через 30 минут или уже в прошлом — просто не шлём
        if triggerDate <= Date() {
            return
        }

        let content = UNMutableNotificationContent()
        content.title = "任务即将到期"
        content.body = "\(task.title) 在 30 分钟后到期。"
        content.sound = .default

        let components = Calendar.current.dateComponents(
            [.year, .month, .day, .hour, .minute],
            from: triggerDate
        )

        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)

        let request = UNNotificationRequest(
            identifier: task.id.uuidString,
            content: content,
            trigger: trigger
        )

        center.add(request) { error in
            if let error = error {
                print("Failed to schedule notification: \(error)")
            }
        }
    }

    func cancelNotification(for task: TaskItem) {
        UNUserNotificationCenter.current()
            .removePendingNotificationRequests(withIdentifiers: [task.id.uuidString])
    }
}
