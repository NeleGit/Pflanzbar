//
//  PlantCareApp.swift
//  PlantCare
//
//  Created by Omid Mohammad on 21.04.26.
//

import SwiftData
import SwiftUI
import TipKit

// App Delegate for handling Quick Actions (home screen long press)
class AppDelegate: NSObject, UIApplicationDelegate {
    static var shortcutAction: String?

    func application(_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        if let shortcutItem = options.shortcutItem {
            AppDelegate.shortcutAction = shortcutItem.type
        }
        let config = UISceneConfiguration(name: nil, sessionRole: connectingSceneSession.role)
        return config
    }

    func application(_ application: UIApplication, performActionFor shortcutItem: UIApplicationShortcutItem, completionHandler: @escaping (Bool) -> Void) {
        handleShortcut(shortcutItem)
        completionHandler(true)
    }

    private func handleShortcut(_ item: UIApplicationShortcutItem) {
        switch item.type {
        case "ScanPlant":
            NotificationCenter.default.post(name: .switchToTab, object: 2)
        case "ManualSearch":
            NotificationCenter.default.post(name: .switchToTab, object: 2)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                NotificationCenter.default.post(name: .openManualSearch, object: nil)
            }
        case "OpenCollection":
            NotificationCenter.default.post(name: .switchToTab, object: 3)
        default:
            break
        }
    }
}

@main
struct PlantCareApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    // Controls whether the splash screen is visible
    @State private var showSplash: Bool = true
    // Shared plant storage (JSON persistence)
    @StateObject private var plantStorage = PlantStorageService()

    init() {
        // Configure TipKit for app intro tips
        try? Tips.configure([
            .displayFrequency(.immediate)
        ])
    }

    var body: some Scene {
        WindowGroup {
            if showSplash {
                SplashView()
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                            withAnimation {
                                showSplash = false
                            }
                            // Handle quick action if app was launched from one
                            if let action = AppDelegate.shortcutAction {
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                                    switch action {
                                    case "ScanPlant":
                                        NotificationCenter.default.post(name: .switchToTab, object: 2)
                                    case "ManualSearch":
                                        NotificationCenter.default.post(name: .switchToTab, object: 2)
                                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                                            NotificationCenter.default.post(name: .openManualSearch, object: nil)
                                        }
                                    case "OpenCollection":
                                        NotificationCenter.default.post(name: .switchToTab, object: 3)
                                    default: break
                                    }
                                    AppDelegate.shortcutAction = nil
                                }
                            }
                        }
                    }
            } else {
                MainView()
                    .environmentObject(plantStorage)
                    .onAppear {
                        NotificationService.shared.clearBadge()
                        NotificationService.shared.scheduleAllReminders(plants: plantStorage.plants)
                    }
            }
        }
        .modelContainer(for: [WishlistPlantItem.self])
    }
}
