//
//  PlantModel.swift
//  PlantCare
//
//  Created by Omid Mohammad on 22.05.26.
//

import Foundation

// Combined plant data from all three APIs
struct PlantModel: Identifiable {
    let id = UUID()

    // From PlantNet (identification)
    var scientificName: String
    var commonName: String
    var commonNames: [String]
    var family: String
    var confidence: Double
    var imageURL: String?

    // From Open Plantbook (care values)
    var minLightLux: Int?
    var maxLightLux: Int?
    var minTemp: Int?
    var maxTemp: Int?
    var minHumidity: Int?
    var maxHumidity: Int?
    var minSoilMoist: Int?
    var maxSoilMoist: Int?
    var minSoilEc: Int?
    var maxSoilEc: Int?
    var plantbookImageURL: String?

    // From Wikipedia (care text)
    var cultivationText: String?
    var wikiExtract: String?
}

// Search result from Open Plantbook
struct PlantbookSearchResult: Identifiable, Sendable {
    let id = UUID()
    let pid: String
    let displayName: String
}
