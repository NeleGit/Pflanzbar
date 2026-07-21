//
//  PlantCareWidgetExtensionBundle.swift
//  PlantCareWidgetExtension
//
//  Created by Nele Heß on 16.07.26.
//

import WidgetKit
import SwiftUI

@main
struct PlantCareWidgetExtensionBundle: WidgetBundle {
    var body: some Widget {
        PlantCareTaskWidget()
        PlantCareWidgetExtensionControl()
        PlantCareWidgetExtensionLiveActivity()
    }
}
