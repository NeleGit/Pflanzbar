//
//  MainView.swift
//  PlantCare
//
//  Created by Omid Mohammad on 11.05.26.
//

import CoreLocation
import SwiftUI
import UserNotifications

// Root view with iOS 26 Liquid Glass tab navigation
struct MainView: View {
    @State private var selectedTab: Int = 0
    @State private var locationManager = CLLocationManager()

    var body: some View {
        TabView(selection: $selectedTab) {
            Tab("Home", systemImage: "house", value: 0) {
                HomeView()
            }

            Tab("Jungle", systemImage: "leaf", value: 1) {
                JungleView()
            }

            Tab("Scan", systemImage: "camera", value: 2) {
                ScanView()
            }

            Tab("Plan", systemImage: "calendar", value: 3) {
                PlanView()
            }

            Tab("Settings", systemImage: "gearshape", value: 4) {
                SettingsView()
            }
        }
        .tint(Color("HTWGreen"))
        .onAppear {
            prepareNotificationPermissionPrompt()
        }
    }

    private func prepareNotificationPermissionPrompt() {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            guard settings.authorizationStatus == .notDetermined else {
                prepareLocationPermissionPrompt()
                return
            }

            requestNotificationPermission()
        }
    }

    private func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { _, error in
            if let error {
                print("Notification permission request failed: \(error.localizedDescription)")
            }

            DispatchQueue.main.async {
                prepareLocationPermissionPrompt()
            }
        }
    }

    private func prepareLocationPermissionPrompt() {
        guard locationManager.authorizationStatus == .notDetermined else { return }

        locationManager.requestWhenInUseAuthorization()
    }
}

#Preview {
    MainView()
}
