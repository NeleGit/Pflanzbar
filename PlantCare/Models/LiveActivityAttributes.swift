//
//  LiveActivityAttributes.swift
//  PlantCare
//
//  Created by Omid Mohammad on 09.07.26.
//

import ActivityKit

// Shared Live Activity attributes (must match Widget Extension)
struct PlantWateringAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        var status: String
        var plantsCount: Int
    }

    var plantName: String
    var roomName: String
}
