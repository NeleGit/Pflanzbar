//
//  WishlistPlantItem.swift
//  PlantCare
//
//  Created by Nele Heß on 12.06.26.
//

import Foundation
import SwiftData

@Model
final class WishlistPlantItem {
    var plantName: String
    var scientificName: String
    var imageURL: String?
    var plantDescription: String
    var wikiURL: String?
    var addedAt: Date

    init(
        plantName: String,
        scientificName: String,
        imageURL: String?,
        plantDescription: String,
        wikiURL: String?,
        addedAt: Date = .now
    ) {
        self.plantName = plantName
        self.scientificName = scientificName
        self.imageURL = imageURL
        self.plantDescription = plantDescription
        self.wikiURL = wikiURL
        self.addedAt = addedAt
    }
}
