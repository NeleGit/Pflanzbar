//
//  CalendarSyncService.swift
//  PlantCare
//
//  Created by Kiro on 20.07.26.
//

import EventKit
import Foundation
import UIKit

// Service that syncs watering schedules with Apple Calendar via EventKit
class CalendarSyncService {
    static let shared = CalendarSyncService()

    private let eventStore = EKEventStore()
    private let calendarTitle = "Pflanzbar 🌱"
    private let calendarIdKey = "pflanzbar_calendar_id"
    private let eventMappingKey = "pflanzbar_event_mapping"

    private init() {}

    // MARK: - Calendar Access

    var hasCalendarAccess: Bool {
        let status = EKEventStore.authorizationStatus(for: .event)
        return status == .fullAccess || status == .writeOnly || status == .authorized
    }

    // MARK: - Get or Create Calendar

    func getOrCreateCalendar() -> EKCalendar? {
        guard hasCalendarAccess else { return nil }

        // Try to find existing calendar by persisted ID
        if let savedId = UserDefaults.standard.string(forKey: calendarIdKey),
           let calendar = eventStore.calendar(withIdentifier: savedId) {
            return calendar
        }

        // Try to find by title (in case ID was lost)
        if let existing = eventStore.calendars(for: .event).first(where: { $0.title == calendarTitle }) {
            UserDefaults.standard.set(existing.calendarIdentifier, forKey: calendarIdKey)
            return existing
        }

        // Create new calendar
        let calendar = EKCalendar(for: .event, eventStore: eventStore)
        calendar.title = calendarTitle
        calendar.cgColor = UIColor.systemGreen.cgColor

        // Use default source
        if let defaultSource = eventStore.defaultCalendarForNewEvents?.source {
            calendar.source = defaultSource
        } else if let localSource = eventStore.sources.first(where: { $0.sourceType == .local }) {
            calendar.source = localSource
        } else {
            return nil
        }

        do {
            try eventStore.saveCalendar(calendar, commit: true)
            UserDefaults.standard.set(calendar.calendarIdentifier, forKey: calendarIdKey)
            return calendar
        } catch {
            return nil
        }
    }

    // MARK: - Sync All Plants

    func syncAllPlants(_ plants: [SavedPlantData]) {
        guard hasCalendarAccess, let calendar = getOrCreateCalendar() else { return }

        var mapping = loadEventMapping()

        // Sync each plant
        for plant in plants {
            guard let nextDate = plant.nextWateringDate else { continue }

            if let eventId = mapping[plant.id.uuidString],
               let event = eventStore.event(withIdentifier: eventId) {
                // Update existing event
                updateEvent(event, for: plant, nextDate: nextDate, calendar: calendar)
            } else {
                // Create new event
                if let eventId = createEvent(for: plant, nextDate: nextDate, calendar: calendar) {
                    mapping[plant.id.uuidString] = eventId
                }
            }
        }

        // Remove orphaned events (plant was deleted)
        let plantIds = Set(plants.map { $0.id.uuidString })
        let orphanedKeys = mapping.keys.filter { !plantIds.contains($0) }
        for key in orphanedKeys {
            if let eventId = mapping[key], let event = eventStore.event(withIdentifier: eventId) {
                try? eventStore.remove(event, span: .futureEvents)
            }
            mapping.removeValue(forKey: key)
        }

        saveEventMapping(mapping)
    }

    // MARK: - Sync Single Plant (after watering)

    func syncPlant(_ plant: SavedPlantData) {
        guard hasCalendarAccess, let calendar = getOrCreateCalendar() else { return }
        guard let nextDate = plant.nextWateringDate else { return }

        var mapping = loadEventMapping()

        if let eventId = mapping[plant.id.uuidString],
           let event = eventStore.event(withIdentifier: eventId) {
            updateEvent(event, for: plant, nextDate: nextDate, calendar: calendar)
        } else {
            if let eventId = createEvent(for: plant, nextDate: nextDate, calendar: calendar) {
                mapping[plant.id.uuidString] = eventId
            }
        }

        saveEventMapping(mapping)
    }

    // MARK: - Remove Event for Plant

    func removeEvent(for plantId: UUID) {
        guard hasCalendarAccess else { return }

        var mapping = loadEventMapping()
        let key = plantId.uuidString

        if let eventId = mapping[key], let event = eventStore.event(withIdentifier: eventId) {
            do {
                try eventStore.remove(event, span: .futureEvents)
            } catch {
                print("CalendarSync: Failed to remove event – \(error.localizedDescription)")
            }
        }

        mapping.removeValue(forKey: key)
        saveEventMapping(mapping)
    }

    // MARK: - Private Helpers

    private func createEvent(for plant: SavedPlantData, nextDate: Date, calendar: EKCalendar) -> String? {
        let event = EKEvent(eventStore: eventStore)
        event.title = "💧 \(plant.displayName) gießen"
        event.isAllDay = true
        event.startDate = nextDate
        event.endDate = nextDate
        event.calendar = calendar

        if let room = plant.room, !room.isEmpty {
            event.notes = "Standort: \(room)"
        }

        // Recurrence: repeat every X days
        let rule = EKRecurrenceRule(
            recurrenceWith: .daily,
            interval: plant.calculatedWateringInterval,
            end: nil
        )
        event.addRecurrenceRule(rule)

        do {
            try eventStore.save(event, span: .futureEvents)
            return event.eventIdentifier
        } catch {
            print("CalendarSync: Failed to save event – \(error.localizedDescription)")
            return nil
        }
    }

    private func updateEvent(_ event: EKEvent, for plant: SavedPlantData, nextDate: Date, calendar: EKCalendar) {
        event.title = "💧 \(plant.displayName) gießen"
        event.startDate = nextDate
        event.endDate = nextDate

        if let room = plant.room, !room.isEmpty {
            event.notes = "Standort: \(room)"
        } else {
            event.notes = nil
        }

        // Update recurrence
        if let existingRules = event.recurrenceRules {
            for rule in existingRules {
                event.removeRecurrenceRule(rule)
            }
        }
        let rule = EKRecurrenceRule(
            recurrenceWith: .daily,
            interval: plant.calculatedWateringInterval,
            end: nil
        )
        event.addRecurrenceRule(rule)

        do {
            try eventStore.save(event, span: .futureEvents)
        } catch {
            print("CalendarSync: Failed to update event – \(error.localizedDescription)")
        }
    }

    // MARK: - Mapping Persistence

    private func loadEventMapping() -> [String: String] {
        UserDefaults.standard.dictionary(forKey: eventMappingKey) as? [String: String] ?? [:]
    }

    private func saveEventMapping(_ mapping: [String: String]) {
        UserDefaults.standard.set(mapping, forKey: eventMappingKey)
    }
}
