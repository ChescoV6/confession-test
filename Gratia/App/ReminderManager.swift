import Foundation
@preconcurrency import UserNotifications

enum ReminderManager {
    static let requestIdentifier = "gratia.confession.reminder"
    static let notificationTitle = "Gratia: a gentle reminder."

    static func requestAuthorization() async -> Bool {
        do {
            return try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])
        } catch {
            return false
        }
    }

    static func cancel() {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [requestIdentifier])
        center.removeDeliveredNotifications(withIdentifiers: [requestIdentifier])
    }

    static func schedule(_ frequency: ReminderFrequency) {
        cancel()
        guard let interval = frequency.interval else {
            return
        }
        let content = UNMutableNotificationContent()
        content.title = notificationTitle
        content.sound = .default
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: interval, repeats: true)
        let request = UNNotificationRequest(identifier: requestIdentifier, content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request, withCompletionHandler: nil)
    }
}
