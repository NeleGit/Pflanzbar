//
//  PlantCareApp.swift
//  PlantCare
//
//  Created by Omid Mohammad on 21.04.26.
//

import SwiftData
import SwiftUI

@main
struct PlantCareApp: App {
    // Controls whether the splash screen is visible
    @State private var showSplash: Bool = true

    var body: some Scene {
        WindowGroup {
            if showSplash {
                SplashView()
                    .onAppear {
                        // Wait 2.5 seconds, then switch to MainView
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                            withAnimation {
                                showSplash = false
                            }
                        }
                    }
            } else {
                MainView()
            }
        }
        .modelContainer(for: [WishlistPlantItem.self, CollectionPlantItem.self])
    }
}
