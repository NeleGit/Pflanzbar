//
//  AppIntent.swift
//  PlantCareWidgetExtension
//
//  Created by Nele Heß on 16.07.26.
//

import AppIntents
import Foundation
import WidgetKit

private enum WidgetSharedStore {
    static let appGroupIdentifier = "group.com.omid.pflanzbar-com.omid.pflanzbar"
    static let plantsFileName = "plants.json"
    static let tasksKey = "plantCareWidgetTasks"
}

private struct WidgetSavedPlantData: Codable, Identifiable {
    var id: UUID = UUID()
    let name: String
    let scientificName: String
    var nickname: String?
    var room: String?
    var potType: String?
    var potDiameter: String?
    var notes: String?
    let imageURL: String?
    var localImagePath: String?
    var maxLux: Int?
    var maxSoilMoist: Int?
    var minTemp: Int?
    var maxTemp: Int?
    var maxHumidity: Int?
    var petFriendly: String?
    var lastWatered: Date?
    var wateringIntervalDays: Int?
    var lastDusted: Date?
    var lastFertilized: Date?
    let addedAt: Date

    var displayName: String {
        if let nickname, !nickname.isEmpty {
            return nickname
        }
        return name
    }

    var calculatedWateringInterval: Int {
        if let wateringIntervalDays, wateringIntervalDays > 0 {
            return wateringIntervalDays
        }
        guard let maxSoilMoist else { return 7 }
        switch maxSoilMoist {
        case 0..<20: return 14
        case 20..<40: return 7
        case 40..<60: return 5
        default: return 3
        }
    }

    var nextWateringDate: Date? {
        guard let lastWatered else { return nil }
        return Calendar.current.date(byAdding: .day, value: calculatedWateringInterval, to: lastWatered)
    }
}

private struct WidgetTask: Codable, Identifiable {
    enum Kind: String, Codable {
        case watering
        case fertilizing
        case dusting
    }

    let id: String
    let plantName: String
    let title: String
    let subtitle: String
    let kind: Kind
    let isDueToday: Bool
    let dueDate: Date
}

private struct WidgetTaskSnapshot: Codable {
    let generatedAt: Date
    var tasks: [WidgetTask]
}

struct CompletePlantTaskIntent: AppIntent {
    static var title: LocalizedStringResource = "Aufgabe erledigen"
    static var description = IntentDescription("Markiert eine Pflanzen-Aufgabe als erledigt.")

    @Parameter(title: "Aufgabe")
    var taskID: String

    init() { }

    init(taskID: String) {
        self.taskID = taskID
    }

    func perform() async throws -> some IntentResult {
        guard let sharedPath = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: WidgetSharedStore.appGroupIdentifier) else {
            WidgetCenter.shared.reloadTimelines(ofKind: "PlantCareTaskWidget")
            return .result()
        }

        let plantsURL = sharedPath.appendingPathComponent(WidgetSharedStore.plantsFileName)
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601

        guard
            let data = try? Data(contentsOf: plantsURL),
            var plants = try? decoder.decode([WidgetSavedPlantData].self, from: data),
            let task = ParsedTaskID(rawValue: taskID),
            let index = plants.firstIndex(where: { $0.id.uuidString == task.plantID })
        else {
            removeTaskFromSnapshot(sharedPath: sharedPath)
            WidgetCenter.shared.reloadTimelines(ofKind: "PlantCareTaskWidget")
            return .result()
        }

        switch task.kind {
        case .watering:
            plants[index].lastWatered = Date()
        case .fertilizing:
            plants[index].lastFertilized = Date()
        case .dusting:
            plants[index].lastDusted = Date()
        }

        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        if let encodedPlants = try? encoder.encode(plants) {
            try? encodedPlants.write(to: plantsURL)
        }

        saveWidgetSnapshot(for: plants, sharedPath: sharedPath)
        WidgetCenter.shared.reloadTimelines(ofKind: "PlantCareTaskWidget")
        return .result()
    }

    private func removeTaskFromSnapshot(sharedPath: URL) {
        let snapshotURL = sharedPath.appendingPathComponent(WidgetSharedStore.tasksKey)
        guard
            let defaults = UserDefaults(suiteName: WidgetSharedStore.appGroupIdentifier),
            let data = defaults.data(forKey: WidgetSharedStore.tasksKey)
        else { return }

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        guard var snapshot = try? decoder.decode(WidgetTaskSnapshot.self, from: data) else { return }
        snapshot.tasks.removeAll { $0.id == taskID }

        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        if let encoded = try? encoder.encode(snapshot) {
            defaults.set(encoded, forKey: WidgetSharedStore.tasksKey)
            try? encoded.write(to: snapshotURL)
        }
    }

    private func saveWidgetSnapshot(for plants: [WidgetSavedPlantData], sharedPath: URL) {
        let snapshot = WidgetTaskSnapshot(generatedAt: Date(), tasks: buildWidgetTasks(from: plants))
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        guard let data = try? encoder.encode(snapshot) else { return }

        UserDefaults(suiteName: WidgetSharedStore.appGroupIdentifier)?.set(data, forKey: WidgetSharedStore.tasksKey)
        try? data.write(to: sharedPath.appendingPathComponent(WidgetSharedStore.tasksKey))
    }

    private func buildWidgetTasks(from plants: [WidgetSavedPlantData]) -> [WidgetTask] {
        let today = Calendar.current.startOfDay(for: Date())
        return plants
            .flatMap { widgetTasks(for: $0, today: today) }
            .filter { $0.kind == .watering && $0.isDueToday }
            .sorted { lhs, rhs in
                if lhs.dueDate == rhs.dueDate {
                    return lhs.title < rhs.title
                }
                return lhs.dueDate < rhs.dueDate
            }
            .prefix(5)
            .map { $0 }
    }

    private func widgetTasks(for plant: WidgetSavedPlantData, today: Date) -> [WidgetTask] {
        let displayName = plant.displayName
        let wateringDate = plant.nextWateringDate ?? today
        let fertilizingDate = Calendar.current.date(byAdding: .day, value: 14, to: plant.lastFertilized ?? plant.addedAt) ?? today
        let dustingDate = Calendar.current.date(byAdding: .day, value: 5, to: plant.lastDusted ?? plant.addedAt) ?? today

        return [
            WidgetTask(
                id: "\(plant.id.uuidString)-watering",
                plantName: displayName,
                title: "\(displayName) gießen",
                subtitle: widgetSubtitle(for: wateringDate, today: today),
                kind: .watering,
                isDueToday: Calendar.current.isDate(wateringDate, inSameDayAs: today) || wateringDate < today,
                dueDate: wateringDate
            ),
            WidgetTask(
                id: "\(plant.id.uuidString)-fertilizing",
                plantName: displayName,
                title: "\(displayName) düngen",
                subtitle: widgetSubtitle(for: fertilizingDate, today: today),
                kind: .fertilizing,
                isDueToday: Calendar.current.isDate(fertilizingDate, inSameDayAs: today) || fertilizingDate < today,
                dueDate: fertilizingDate
            ),
            WidgetTask(
                id: "\(plant.id.uuidString)-dusting",
                plantName: displayName,
                title: "\(displayName) Blätter abwischen",
                subtitle: widgetSubtitle(for: dustingDate, today: today),
                kind: .dusting,
                isDueToday: Calendar.current.isDate(dustingDate, inSameDayAs: today) || dustingDate < today,
                dueDate: dustingDate
            )
        ]
    }

    private func widgetSubtitle(for dueDate: Date, today: Date) -> String {
        let dueDay = Calendar.current.startOfDay(for: dueDate)
        let days = Calendar.current.dateComponents([.day], from: today, to: dueDay).day ?? 0

        switch days {
        case ..<0: return "Heute"
        case 0: return "Heute"
        case 1: return "Morgen"
        default: return "In \(days) Tagen"
        }
    }
}

private struct ParsedTaskID {
    enum Kind {
        case watering
        case fertilizing
        case dusting
    }

    let plantID: String
    let kind: Kind

    init?(rawValue: String) {
        if rawValue.hasSuffix("-watering") {
            plantID = String(rawValue.dropLast("-watering".count))
            kind = .watering
        } else if rawValue.hasSuffix("-fertilizing") {
            plantID = String(rawValue.dropLast("-fertilizing".count))
            kind = .fertilizing
        } else if rawValue.hasSuffix("-dusting") {
            plantID = String(rawValue.dropLast("-dusting".count))
            kind = .dusting
        } else {
            return nil
        }
    }
}

struct ConfigurationAppIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource { "Configuration" }
    static var description: IntentDescription { "PlantCare Widget-Konfiguration." }

    @Parameter(title: "Favorite Emoji", default: "🌱")
    var favoriteEmoji: String
}
