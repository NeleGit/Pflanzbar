//
//  NotificationService.swift
//  PlantCare
//
//  Created by Omid Mohammad on 09.07.26.
//

import UserNotifications
import UIKit

// Service for scheduling local watering reminder notifications
class NotificationService {
    static let shared = NotificationService()

    private let enabledKey = "notificationsEnabled"

    var isEnabled: Bool {
        get { UserDefaults.standard.object(forKey: enabledKey) as? Bool ?? true }
        set { UserDefaults.standard.set(newValue, forKey: enabledKey) }
    }

    // Request notification permission
    func requestPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, error in
            if granted {
                print("[Notifications] Permission granted")
            } else {
                print("[Notifications] Permission denied: \(error?.localizedDescription ?? "")")
            }
        }
    }

    // Clear the badge number on app icon
    func clearBadge() {
        DispatchQueue.main.async {
            UIApplication.shared.applicationIconBadgeNumber = 0
        }
        UNUserNotificationCenter.current().setBadgeCount(0)
    }

    // Schedule a watering reminder for a plant (always at 9:00)
    func scheduleWateringReminder(plantId: String, plantName: String, room: String?, nextWateringDate: Date) {
        guard isEnabled else { return }

        let content = UNMutableNotificationContent()
        content.title = "🌿 \(plantName) gießen"
        if let room = room {
            content.body = "\(plantName) im \(room) braucht Wasser!"
        } else {
            content.body = "\(plantName) braucht heute Wasser!"
        }
        content.sound = .default

        // Set trigger for the watering date at 9:00
        var dateComponents = Calendar.current.dateComponents([.year, .month, .day], from: nextWateringDate)
        dateComponents.hour = 9
        dateComponents.minute = 0

        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: false)
        let request = UNNotificationRequest(identifier: "watering-\(plantId)", content: content, trigger: trigger)

        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("[Notifications] Error scheduling: \(error)")
            }
        }
    }

    // Cancel a specific plant's notification
    func cancelReminder(plantId: String) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ["watering-\(plantId)"])
    }

    // Cancel all notifications
    func cancelAll() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }

    // Schedule reminders for all due plants
    func scheduleAllReminders(plants: [SavedPlantData]) {
        guard isEnabled else {
            cancelAll()
            return
        }

        cancelAll()

        for plant in plants {
            guard let nextDate = plant.nextWateringDate else { continue }
            if nextDate > Date() {
                scheduleWateringReminder(
                    plantId: plant.id.uuidString,
                    plantName: plant.displayName,
                    room: plant.room,
                    nextWateringDate: nextDate
                )
            }
        }
    }

    // ⚠️ DEBUG: Schedule a test notification in 5 seconds
    func scheduleTestNotification() {
        let content = UNMutableNotificationContent()
        content.title = "🌿 Monstera gießen"
        content.body = "Deine Monstera im Wohnzimmer braucht Wasser!"
        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 5, repeats: false)
        let request = UNNotificationRequest(identifier: "test-notification", content: content, trigger: trigger)

        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("[Notifications] Test error: \(error)")
            }
        }
    }
}
