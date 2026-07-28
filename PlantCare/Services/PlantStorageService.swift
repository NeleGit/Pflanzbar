//
//  PlantStorageService.swift
//  PlantCare
//
//  Created by Omid Mohammad on 19.06.26.
//

import Foundation
import Combine
import SwiftUI
import WidgetKit

private enum WidgetSharedStore {
    static let appGroupIdentifier = "group.com.omid.pflanzbar-com.omid.pflanzbar"
    static let tasksKey = "plantCareWidgetTasks"
}

private struct PlantCareWidgetTask: Codable, Hashable, Identifiable {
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

private struct PlantCareWidgetSnapshot: Codable {
    let generatedAt: Date
    let tasks: [PlantCareWidgetTask]
}

// Service that reads and writes plant collection as JSON
class PlantStorageService: ObservableObject {
    @Published var plants: [SavedPlantData] = []
    @Published var rooms: [String] = ["Wohnzimmer", "Schlafzimmer", "Küche", "Balkon"]

    private let plantsFileName = "plants.json"
    private let roomsFileName = "rooms.json"

    init() {
        loadPlants()
        loadRooms()
        saveWidgetSnapshot()
        
        // Sync watering events with Apple Calendar on launch
        CalendarSyncService.shared.syncAllPlants(plants)
    }

    // MARK: - Plants

    func addPlant(_ plant: SavedPlantData) {
        plants.append(plant)
        savePlants()
        CalendarSyncService.shared.syncPlant(plant)
        if let nextDate = plant.nextWateringDate {
            NotificationService.shared.scheduleWateringReminder(
                plantId: plant.id.uuidString,
                plantName: plant.displayName,
                room: plant.room,
                nextWateringDate: nextDate
            )
        }
    }

    // Import plants from JSON data (merges, skips duplicates by scientificName)
    func importPlants(from data: Data) -> Int {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        
        // Try decoding as array first, then as single plant
        var importedPlants: [SavedPlantData] = []
        if let plantsArray = try? decoder.decode([SavedPlantData].self, from: data) {
            importedPlants = plantsArray
        } else if let singlePlant = try? decoder.decode(SavedPlantData.self, from: data) {
            importedPlants = [singlePlant]
        } else {
            return 0
        }

        var addedCount = 0
        for var plant in importedPlants {
            // Give new ID to avoid conflicts
            plant.id = UUID()
            // Check if already exists (by scientific name + room)
            let exists = plants.contains { $0.scientificName == plant.scientificName && $0.room == plant.room }
            if !exists {
                plants.append(plant)
                // Add room if not yet known
                if let room = plant.room, !room.isEmpty, !rooms.contains(room) {
                    rooms.append(room)
                }
                addedCount += 1
            }
        }

        if addedCount > 0 {
            savePlants()
            saveRooms()
        }
        return addedCount
    }

    func removePlant(id: UUID) {
        plants.removeAll { $0.id == id }
        savePlants()
        CalendarSyncService.shared.removeEvent(for: id)
        NotificationService.shared.cancelReminder(plantId: id.uuidString)
    }

    func updatePlant(_ plant: SavedPlantData) {
        if let index = plants.firstIndex(where: { $0.id == plant.id }) {
            plants[index] = plant
            savePlants()
            CalendarSyncService.shared.syncPlant(plants[index])
        }
    }

    // Mark a plant as watered (sets lastWatered to now)
    func waterPlant(id: UUID) {
        if let index = plants.firstIndex(where: { $0.id == id }) {
            plants[index].lastWatered = Date()
            savePlants()

            // Schedule next watering notification
            if let nextDate = plants[index].nextWateringDate {
                NotificationService.shared.scheduleWateringReminder(
                    plantId: id.uuidString,
                    plantName: plants[index].displayName,
                    room: plants[index].room,
                    nextWateringDate: nextDate
                )
            }

            // Sync with calendar
            CalendarSyncService.shared.syncPlant(plants[index])
        }
    }

    // Mark a plant as dusted (sets lastDusted to now)
    func dustPlant(id: UUID) {
        if let index = plants.firstIndex(where: { $0.id == id }) {
            plants[index].lastDusted = Date()
            savePlants()
        }
    }

    // Mark a plant as fertilized (sets lastFertilized to now)
    func fertilizePlant(id: UUID) {
        if let index = plants.firstIndex(where: { $0.id == id }) {
            plants[index].lastFertilized = Date()
            savePlants()
        }
    }

    // Save a user photo for a plant and update the localImagePath
    func saveUserPhoto(_ image: UIImage, for plantId: UUID) {
        let fileName = "\(plantId.uuidString).jpg"
        let url = getFileURL(fileName)
        if let data = image.jpegData(compressionQuality: 0.8) {
            try? data.write(to: url)
            if let index = plants.firstIndex(where: { $0.id == plantId }) {
                plants[index].localImagePath = fileName
                savePlants()
            }
        }
    }

    // Load a user photo from Documents
    func loadUserPhoto(for plant: SavedPlantData) -> UIImage? {
        guard let path = plant.localImagePath else { return nil }
        let url = getFileURL(path)
        guard let data = try? Data(contentsOf: url) else { return nil }
        return UIImage(data: data)
    }

    // MARK: - Rooms

    func addRoom(_ room: String) {
        guard !rooms.contains(room) else { return }
        rooms.append(room)
        saveRooms()
    }

    func removeRoom(_ room: String) {
        rooms.removeAll { $0 == room }
        saveRooms()
    }

    // ⚠️ DEBUG ONLY – Remove before release!
    func clearAllData() {
        plants = []
        rooms = ["Wohnzimmer", "Schlafzimmer", "Küche", "Balkon"]
        savePlants()
        saveRooms()
    }

    func moveRooms(from source: IndexSet, to destination: Int) {
        rooms.move(fromOffsets: source, toOffset: destination)
        saveRooms()
    }

    func movePlants(in room: String, from source: IndexSet, to destination: Int) {
        // Get indices of plants in this room within the main array
        let roomPlantIndices = plants.enumerated()
            .filter { ($0.element.room ?? "Sonstige") == room }
            .map { $0.offset }

        // Convert local offsets to global indices
        var reorderedIndices = roomPlantIndices
        let sourceIndices = source.map { roomPlantIndices[$0] }
        reorderedIndices.removeAll { sourceIndices.contains($0) }

        let adjustedDestination = min(destination, reorderedIndices.count)
        for (i, idx) in sourceIndices.enumerated() {
            reorderedIndices.insert(idx, at: adjustedDestination + i)
        }

        // Rebuild the plants array with new order for this room
        var newPlants: [SavedPlantData] = []
        var roomPlants = reorderedIndices.map { plants[$0] }
        for plant in plants {
            if (plant.room ?? "Sonstige") == room {
                if !roomPlants.isEmpty {
                    newPlants.append(roomPlants.removeFirst())
                }
            } else {
                newPlants.append(plant)
            }
        }
        plants = newPlants
        savePlants()
    }

    // MARK: - JSON Persistence

    func savePlants() {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        guard let data = try? encoder.encode(plants) else { return }
        let url = getFileURL(plantsFileName)
        try? data.write(to: url)
        saveWidgetSnapshot()
    }

    private func loadPlants() {
        let url = getFileURL(plantsFileName)
        guard let data = try? Data(contentsOf: url) else { return }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        plants = (try? decoder.decode([SavedPlantData].self, from: data)) ?? []
    }

    private func saveRooms() {
        guard let data = try? JSONEncoder().encode(rooms) else { return }
        let url = getFileURL(roomsFileName)
        try? data.write(to: url)
    }

    private func loadRooms() {
        let url = getFileURL(roomsFileName)
        guard let data = try? Data(contentsOf: url) else { return }
        let decoded = (try? JSONDecoder().decode([String].self, from: data)) ?? []
        if !decoded.isEmpty {
            rooms = decoded
        }
        // Keep default rooms if file was empty
    }

    // Get file URL in Documents directory
    private func getFileURL(_ fileName: String) -> URL {
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let documentsURL = documentsPath.appendingPathComponent(fileName)

        guard let sharedPath = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: WidgetSharedStore.appGroupIdentifier) else {
            return documentsURL
        }

        let sharedURL = sharedPath.appendingPathComponent(fileName)
        if !FileManager.default.fileExists(atPath: sharedURL.path),
           FileManager.default.fileExists(atPath: documentsURL.path) {
            try? FileManager.default.copyItem(at: documentsURL, to: sharedURL)
        }

        return sharedURL
    }

    private func saveWidgetSnapshot() {
        let snapshot = PlantCareWidgetSnapshot(generatedAt: Date(), tasks: buildWidgetTasks())
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601

        guard
            let data = try? encoder.encode(snapshot),
            let defaults = UserDefaults(suiteName: WidgetSharedStore.appGroupIdentifier)
        else {
            return
        }

        defaults.set(data, forKey: WidgetSharedStore.tasksKey)
        WidgetCenter.shared.reloadTimelines(ofKind: "PlantCareTaskWidget")
    }

    private func buildWidgetTasks() -> [PlantCareWidgetTask] {
        let today = Calendar.current.startOfDay(for: Date())

        return plants
            .flatMap { plant in
                widgetTasks(for: plant, today: today)
            }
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

    private func widgetTasks(for plant: SavedPlantData, today: Date) -> [PlantCareWidgetTask] {
        let displayName = plant.displayName
        let wateringDate = plant.nextWateringDate ?? today
        let fertilizingDate = Calendar.current.date(byAdding: .day, value: 14, to: plant.lastFertilized ?? plant.addedAt) ?? today
        let dustingDate = Calendar.current.date(byAdding: .day, value: 5, to: plant.lastDusted ?? plant.addedAt) ?? today

        return [
            PlantCareWidgetTask(
                id: "\(plant.id.uuidString)-watering",
                plantName: displayName,
                title: "\(displayName) gießen",
                subtitle: widgetSubtitle(for: wateringDate, today: today),
                kind: .watering,
                isDueToday: Calendar.current.isDate(wateringDate, inSameDayAs: today) || wateringDate < today,
                dueDate: wateringDate
            ),
            PlantCareWidgetTask(
                id: "\(plant.id.uuidString)-fertilizing",
                plantName: displayName,
                title: "\(displayName) düngen",
                subtitle: widgetSubtitle(for: fertilizingDate, today: today),
                kind: .fertilizing,
                isDueToday: Calendar.current.isDate(fertilizingDate, inSameDayAs: today) || fertilizingDate < today,
                dueDate: fertilizingDate
            ),
            PlantCareWidgetTask(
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
        case ..<0:
            return "Heute"
        case 0:
            return "Heute"
        case 1:
            return "Morgen"
        default:
            return "In \(days) Tagen"
        }
    }
}
