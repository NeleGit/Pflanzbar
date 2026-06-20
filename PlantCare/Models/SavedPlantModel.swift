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
    // Care values from Plantbook
    var maxLux: Int?
    var maxSoilMoist: Int?
    var minTemp: Int?
    var maxTemp: Int?
    var maxHumidity: Int?
    var petFriendly: String?
    // Watering
    var lastWatered: Date?
    var wateringIntervalDays: Int?
    let addedAt: Date

    var displayName: String {
        if let nickname = nickname, !nickname.isEmpty {
            return nickname
        }
        return name
    }
}
