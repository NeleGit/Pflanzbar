//
//  CollectionPlantItem.swift
//  PlantCare
//
//  Created by Nele Heß on 12.06.26.
//

import Foundation
import SwiftData

@Model
final class CollectionPlantItem {
    var plantName: String
    var scientificName: String
    var imageURL: String?
    var room: String?
    var nextWatering: String
    var nextFertilizing: String
    var addedAt: Date

    init(
        plantName: String,
        scientificName: String,
        imageURL: String?,
        room: String? = nil,
        nextWatering: String = "Heute",
        nextFertilizing: String = "In 2 Wochen",
        addedAt: Date = .now
    ) {
        self.plantName = plantName
        self.scientificName = scientificName
        self.imageURL = imageURL
        self.room = room
        self.nextWatering = nextWatering
        self.nextFertilizing = nextFertilizing
        self.addedAt = addedAt
    }
}
