//
//  SavedPlantModel.swift
//  PlantCare
//
//  Created by Omid Mohammad on 19.06.26.
//

import Foundation

// Plant model that gets saved to JSON
struct SavedPlantData: Codable, Identifiable {
    var id: UUID = UUID()
    let name: String
    let scientificName: String
    var nickname: String?
    var room: String?
    var potType: String?
    var potDiameter: String?
    var notes: String?
    let imageURL: String?
    // Local user photo (saved in Documents)
    var localImagePath: String?
    // Care values from Plantbook
    var maxLux: Int?
    var minLux: Int?
    var maxSoilMoist: Int?
    var minTemp: Int?
    var maxTemp: Int?
    var minHumidity: Int?
    var maxHumidity: Int?
    var minSoilEc: Int?
    var maxSoilEc: Int?
    var petFriendly: String?
    // PlantNet data
    var family: String?
    var commonNames: [String]?
    var confidence: Double?
    // Wikipedia data
    var wikiDescription: String?
    var cultivationText: String?
    var wikiURL: String?
    // Watering
    var lastWatered: Date?
    var wateringIntervalDays: Int?
    // Dusting
    var lastDusted: Date?
    // Fertilizing
    var lastFertilized: Date? = nil
    let addedAt: Date

    var displayName: String {
        if let nickname = nickname, !nickname.isEmpty {
            return nickname
        }
        return name
    }

    // Calculated watering interval from soil moisture data (takes the last/max day)
    var calculatedWateringInterval: Int {
        if let interval = wateringIntervalDays, interval > 0 {
            return interval
        }
        guard let maxSoil = maxSoilMoist else { return 7 } // Default: 7 days
        switch maxSoil {
        case 0..<20: return 14   // "Alle 10-14 Tage" → 14
        case 20..<40: return 7   // "Alle 5-7 Tage" → 7
        case 40..<60: return 5   // "Alle 3-5 Tage" → 5
        default: return 3        // "Alle 2-3 Tage" → 3
        }
    }

    // Next watering date (calculated from lastWatered + interval)
    var nextWateringDate: Date? {
        guard let lastWatered = lastWatered else { return nil }
        return Calendar.current.date(byAdding: .day, value: calculatedWateringInterval, to: lastWatered)
    }

    // Days until next watering (negative = overdue)
    var daysUntilWatering: Int? {
        guard let nextDate = nextWateringDate else { return nil }
        return Calendar.current.dateComponents([.day], from: Calendar.current.startOfDay(for: Date()), to: Calendar.current.startOfDay(for: nextDate)).day
    }

    // Watering status label
    var wateringStatusLabel: String {
        guard let days = daysUntilWatering else { return "Noch nie gegossen" }
        switch days {
        case ..<0: return "Überfällig (\(abs(days)) Tag\(abs(days) == 1 ? "" : "e"))"
        case 0: return "Heute fällig"
        case 1: return "Morgen"
        default: return "In \(days) Tagen"
        }
    }

    // Is watering overdue or due today?
    var isWateringDue: Bool {
        guard let days = daysUntilWatering else { return false }
        return days <= 0
    }
}
