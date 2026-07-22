//
//  AppShortcuts.swift
//  PlantCare
//
//  Created by Kiro on 23.07.26.
//

import AppIntents

// App Shortcut: Open Plant Scanner
// User can assign this to the iPhone Action Button via Settings → Action Button → Shortcut
struct OpenPlantScannerIntent: AppIntent {
    static var title: LocalizedStringResource = "Pflanze scannen"
    static var description: IntentDescription = "Öffnet den Pflanzenscanner in Pflanzbar"
    static var openAppWhenRun: Bool = true

    func perform() async throws -> some IntentResult {
        // Post notification to switch to scan tab
        await MainActor.run {
            NotificationCenter.default.post(name: .switchToTab, object: 2)
        }
        return .result()
    }
}

// App Shortcut: Open Collection
struct OpenCollectionIntent: AppIntent {
    static var title: LocalizedStringResource = "Sammlung öffnen"
    static var description: IntentDescription = "Öffnet deine Pflanzensammlung in Pflanzbar"
    static var openAppWhenRun: Bool = true

    func perform() async throws -> some IntentResult {
        await MainActor.run {
            NotificationCenter.default.post(name: .switchToTab, object: 3)
        }
        return .result()
    }
}

// Register App Shortcuts (shows in Shortcuts app and Action Button settings)
struct PlantCareShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: OpenPlantScannerIntent(),
            phrases: [
                "Scanne eine Pflanze mit \(.applicationName)",
                "Pflanze erkennen mit \(.applicationName)",
                "\(.applicationName) Scanner öffnen"
            ],
            shortTitle: "Pflanze scannen",
            systemImageName: "camera.macro"
        )
        AppShortcut(
            intent: OpenCollectionIntent(),
            phrases: [
                "Zeig meine Pflanzen in \(.applicationName)",
                "\(.applicationName) Sammlung öffnen"
            ],
            shortTitle: "Sammlung öffnen",
            systemImageName: "leaf.fill"
        )
    }
}
