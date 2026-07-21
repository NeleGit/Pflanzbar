//
//  MainView.swift
//  PlantCare
//
//  Created by Omid Mohammad on 11.05.26.
//

import SwiftUI

// Notification names for cross-view navigation
extension Notification.Name {
    static let switchToTab = Notification.Name("switchToTab")
    static let openManualSearch = Notification.Name("openManualSearch")
    static let openManualAddPlant = Notification.Name("openManualAddPlant")
    static let dismissAllSheets = Notification.Name("dismissAllSheets")
}

// Root view with iOS 26 Liquid Glass tab navigation
struct MainView: View {
    @State private var selectedTab: Int = 0
    @State private var permissionCoordinator = PermissionCoordinator()

    var body: some View {
        TabView(selection: $selectedTab) {
            Tab("Home", systemImage: "house", value: 0) {
                HomeView()
            }

            Tab("Entdecken", systemImage: "safari", value: 1) {
                JungleView()
            }

            Tab("Scan", systemImage: "camera", value: 2) {
                ScanView(permissionCoordinator: permissionCoordinator)
            }

            Tab("Sammlung", systemImage: "camera.macro", value: 3) {
                PlanView {
                    selectedTab = 2
                }
            }

            Tab("Settings", systemImage: "gearshape", value: 4) {
                SettingsView()
            }
        }
        .tint(Color("HTWGreen"))
        .onAppear {
            permissionCoordinator.requestStartupPermissions()
        }
        .onChange(of: selectedTab) { _, newTab in
            guard newTab == 2 else { return }
            permissionCoordinator.requestCameraPermissionIfNeeded()
        }
        .onReceive(NotificationCenter.default.publisher(for: .switchToTab)) { notification in
            if let tab = notification.object as? Int {
                selectedTab = tab
            }
        }
        .onOpenURL { url in
            guard url.scheme == "plantcare" else { return }
            if url.host == "collection" {
                selectedTab = 3
            } else if url.host == "scan" {
                selectedTab = 2
            } else if url.host == "discover" {
                selectedTab = 1
            } else if url.host == "home" {
                selectedTab = 0
            }
        }
    }
}

#Preview {
    MainView()
        .environmentObject(PlantStorageService())
}
