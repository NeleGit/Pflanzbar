//
//  NotificationService.swift
//  PlantCare
//
//  Created by Omid Mohammad on 09.07.26.
//

import UserNotifications

// Service for scheduling local watering reminder notifications
class NotificationService {
    static let shared = NotificationService()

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

    // Schedule a watering reminder for a plant
    func scheduleWateringReminder(plantId: String, plantName: String, room: String?, nextWateringDate: Date, hour: Int = 9, minute: Int = 0) {
        let content = UNMutableNotificationContent()
        content.title = "🌿 \(plantName) gießen"
        if let room = room {
            content.body = "\(plantName) im \(room) braucht Wasser!"
        } else {
            content.body = "\(plantName) braucht heute Wasser!"
        }
        content.sound = .default
        content.badge = 1

        // Set trigger for the watering date at specified time
        var dateComponents = Calendar.current.dateComponents([.year, .month, .day], from: nextWateringDate)
        dateComponents.hour = hour
        dateComponents.minute = minute

        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: false)
        let request = UNNotificationRequest(identifier: "watering-\(plantId)", content: content, trigger: trigger)

        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("[Notifications] Error scheduling: \(error)")
            } else {
                print("[Notifications] Scheduled for \(plantName) on \(nextWateringDate)")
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
    func scheduleAllReminders(plants: [SavedPlantData], hour: Int = 9, minute: Int = 0) {
        // First cancel all existing
        cancelAll()

        // Schedule new ones for plants with upcoming watering dates
        for plant in plants {
            guard let nextDate = plant.nextWateringDate else { continue }
            // Only schedule if in the future
            if nextDate > Date() {
                scheduleWateringReminder(
                    plantId: plant.id.uuidString,
                    plantName: plant.displayName,
                    room: plant.room,
                    nextWateringDate: nextDate,
                    hour: hour,
                    minute: minute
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
            } else {
                print("[Notifications] Test notification in 5 seconds!")
            }
        }
    }
}
