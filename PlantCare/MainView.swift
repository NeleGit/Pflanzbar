//
//  MainView.swift
//  PlantCare
//
//  Created by Omid Mohammad on 11.05.26.
//

import SwiftUI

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
    }
}

#Preview {
    MainView()
}
