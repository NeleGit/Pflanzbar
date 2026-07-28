//
//  SettingsView.swift
//  PlantCare
//
//  Created by Omid Mohammad on 13.05.26.
//

import SwiftUI
import AVFoundation
import Photos
import UniformTypeIdentifiers
import CoreLocation
import EventKit
import TipKit

// Settings screen: App preferences and user profile
struct SettingsView: View {
    // Storage access for debug reset
    @EnvironmentObject var plantStorage: PlantStorageService
    // Toggle state for notifications
    @State private var notificationsEnabled: Bool = NotificationService.shared.isEnabled
    // Import
    @State private var showImportPicker: Bool = false
    @State private var importResultMessage: String? = nil
    // Permission states
    @State private var cameraStatus: String = "..."
    @State private var photosStatus: String = "..."
    @State private var locationStatus: String = "..."
    @State private var calendarStatus: String = "..."

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    headerSection

                // Section 1: Notifications
                VStack(alignment: .leading, spacing: 12) {
                    Text("Benachrichtigungen")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(Color("DarkGreen").opacity(0.5))
                        .textCase(.uppercase)

                    VStack(spacing: 0) {
                        Toggle("Gieß-Erinnerungen", isOn: $notificationsEnabled)
                            .tint(Color("HTWGreen"))
                            .padding()
                            .onChange(of: notificationsEnabled) { _, newValue in
                                NotificationService.shared.isEnabled = newValue
                                if newValue {
                                    NotificationService.shared.scheduleAllReminders(plants: plantStorage.plants)
                                } else {
                                    NotificationService.shared.cancelAll()
                                }
                            }
                    }
                    .glassBox(cornerRadius: 14)
                }

                // Section 2: Permissions
                VStack(alignment: .leading, spacing: 12) {
                    Text("Berechtigungen")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(Color("DarkGreen").opacity(0.5))
                        .textCase(.uppercase)

                    VStack(spacing: 0) {
                        permissionRow(icon: "camera.fill", title: "Kamera", status: cameraStatus)
                        Divider()
                        permissionRow(icon: "photo.fill", title: "Fotos", status: photosStatus)
                        Divider()
                        permissionRow(icon: "location.fill", title: "Standort", status: locationStatus)
                        Divider()
                        permissionRow(icon: "calendar", title: "Kalender", status: calendarStatus)
                    }
                    .glassBox(cornerRadius: 14)

                    // Open settings button
                    Button {
                        if let url = URL(string: UIApplication.openSettingsURLString) {
                            UIApplication.shared.open(url)
                        }
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "gear")
                            Text("In Einstellungen ändern")
                        }
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Color("HTWGreen"))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(Color("HTWGreen").opacity(0.08))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                }

                // Section 3: About (opens separate page)
                VStack(alignment: .leading, spacing: 12) {
                    NavigationLink {
                        AboutView()
                    } label: {
                        HStack {
                            Image(systemName: "info.circle")
                                .font(.system(size: 16))
                                .foregroundColor(Color("HTWGreen"))
                            Text("Über & Quellen")
                                .font(.system(size: 15, weight: .medium))
                                .foregroundColor(Color("DarkGreen"))
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.system(size: 13))
                                .foregroundColor(Color("DarkGreen").opacity(0.4))
                        }
                        .padding()
                        .glassBox(cornerRadius: 14)
                    }
                }

                // Section 4: Export Collection
                VStack(alignment: .leading, spacing: 12) {
                    Text("Sammlung exportieren")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(Color("DarkGreen"))

                    HStack(spacing: 10) {
                        // PDF Export
                        Button {
                            let pdfData = PlantExportService.generateCollectionPDF(
                                plants: plantStorage.plants,
                                rooms: plantStorage.rooms
                            )
                            let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent("Meine_Pflanzensammlung.pdf")
                            try? pdfData.write(to: tempURL)
                            presentShareSheet(items: [tempURL])
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "doc.richtext")
                                Text("Als PDF")
                            }
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(Color("HTWGreen"))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(Color("HTWGreen").opacity(0.2))
                            .clipShape(Capsule())
                        }

                        // JSON Export
                        Button {
                            if let jsonData = PlantExportService.exportJSON(plants: plantStorage.plants) {
                                let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent("Meine_Pflanzensammlung.json")
                                try? jsonData.write(to: tempURL)
                                presentShareSheet(items: [tempURL])
                            }
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "curlybraces")
                                Text("Als JSON")
                            }
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(Color("HTWGreen"))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(Color("HTWGreen").opacity(0.2))
                            .clipShape(Capsule())
                        }
                    }

                    Text("\(plantStorage.plants.count) Pflanzen in \(plantStorage.rooms.count) Räumen")
                        .font(.system(size: 12))
                        .foregroundColor(Color("DarkGreen").opacity(0.5))

                    // Import button
                    Button {
                        showImportPicker = true
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "square.and.arrow.down")
                            Text("Sammlung importieren (JSON)")
                        }
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Color("DarkGreen"))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(Color("DarkGreen").opacity(0.08))
                        .clipShape(Capsule())
                    }

                    if let message = importResultMessage {
                        Text(message)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(Color("HTWGreen"))
                    }
                }
                .fileImporter(isPresented: $showImportPicker, allowedContentTypes: [.json]) { result in
                    switch result {
                    case .success(let url):
                        guard url.startAccessingSecurityScopedResource() else { return }
                        defer { url.stopAccessingSecurityScopedResource() }
                        if let data = try? Data(contentsOf: url) {
                            let count = plantStorage.importPlants(from: data)
                            importResultMessage = count > 0 ? "✅ \(count) Pflanze(n) importiert!" : "Keine neuen Pflanzen (bereits vorhanden)"
                        }
                    case .failure:
                        importResultMessage = "❌ Import fehlgeschlagen"
                    }
                }

                // ⚠️ DEBUG ONLY – Remove this section before release!
                VStack(alignment: .leading, spacing: 12) {
                    Text("🛠 Debug (Dev Only)")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.red)

                    Button {
                        plantStorage.plants.removeAll()
                        plantStorage.rooms = ["Wohnzimmer", "Schlafzimmer", "Küche", "Balkon"]
                        plantStorage.clearAllData()
                    } label: {
                        HStack {
                            Image(systemName: "trash")
                            Text("Alle Daten löschen (JSON reset)")
                        }
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(Color.red)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                    }

                    // ⚠️ DEBUG ONLY – Add test plants that are overdue
                    Button {
                        let overduePlant = SavedPlantData(
                            name: "Test-Monstera",
                            scientificName: "Monstera deliciosa",
                            nickname: "Überfällige Monsti",
                            room: "Wohnzimmer",
                            imageURL: "https://opb-img.plantbook.io/monstera%20deliciosa.jpg",
                            maxSoilMoist: 45,
                            lastWatered: Calendar.current.date(byAdding: .day, value: -10, to: Date()),
                            wateringIntervalDays: 5,
                            addedAt: Date()
                        )
                        let dueTodayPlant = SavedPlantData(
                            name: "Test-Aloe",
                            scientificName: "Aloe vera",
                            nickname: "Heute-fällige Aloe",
                            room: "Küche",
                            imageURL: "https://opb-img.plantbook.io/aloe%20vera.jpg",
                            maxSoilMoist: 20,
                            lastWatered: Calendar.current.date(byAdding: .day, value: -7, to: Date()),
                            wateringIntervalDays: 7,
                            addedAt: Date()
                        )
                        let in1Day = SavedPlantData(
                            name: "Test-Ficus",
                            scientificName: "Ficus lyrata",
                            nickname: "Morgen-Ficus",
                            room: "Schlafzimmer",
                            imageURL: "https://opb-img.plantbook.io/ficus%20lyrata.jpg",
                            maxSoilMoist: 40,
                            lastWatered: Calendar.current.date(byAdding: .day, value: -4, to: Date()),
                            wateringIntervalDays: 5,
                            addedAt: Date()
                        )
                        let in2Days = SavedPlantData(
                            name: "Test-Calathea",
                            scientificName: "Calathea orbifolia",
                            nickname: "Übermorgen-Calathea",
                            room: "Wohnzimmer",
                            imageURL: "https://opb-img.plantbook.io/calathea%20orbifolia.jpg",
                            maxSoilMoist: 50,
                            lastWatered: Calendar.current.date(byAdding: .day, value: -3, to: Date()),
                            wateringIntervalDays: 5,
                            addedAt: Date()
                        )
                        let in3Days = SavedPlantData(
                            name: "Test-Pilea",
                            scientificName: "Pilea peperomioides",
                            nickname: "In-3-Tagen-Pilea",
                            room: "Küche",
                            imageURL: "https://opb-img.plantbook.io/pilea%20peperomioides.jpg",
                            maxSoilMoist: 35,
                            lastWatered: Calendar.current.date(byAdding: .day, value: -4, to: Date()),
                            wateringIntervalDays: 7,
                            addedAt: Date()
                        )
                        let in4Days = SavedPlantData(
                            name: "Test-Sansevieria",
                            scientificName: "Sansevieria trifasciata",
                            nickname: "In-4-Tagen-Sansevie",
                            room: "Balkon",
                            imageURL: "https://opb-img.plantbook.io/sansevieria%20trifasciata.jpg",
                            maxSoilMoist: 15,
                            lastWatered: Calendar.current.date(byAdding: .day, value: -10, to: Date()),
                            wateringIntervalDays: 14,
                            addedAt: Date()
                        )
                        plantStorage.addPlant(overduePlant)
                        plantStorage.addPlant(dueTodayPlant)
                        plantStorage.addPlant(in1Day)
                        plantStorage.addPlant(in2Days)
                        plantStorage.addPlant(in3Days)
                        plantStorage.addPlant(in4Days)
                    } label: {
                        HStack {
                            Image(systemName: "plus.circle")
                            Text("2 überfällige Test-Pflanzen hinzufügen")
                        }
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(Color.orange)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                    }

                    // ⚠️ DEBUG ONLY – Reset TipKit (show tips again)
                    Button {
                        try? Tips.resetDatastore()
                        HomeTip.hasBeenSeen = false
                        ScanTip.hasBeenSeen = false
                        CollectionTip.hasBeenSeen = false
                    } label: {
                        HStack {
                            Image(systemName: "arrow.counterclockwise")
                            Text("Tips zurücksetzen")
                        }
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(Color.blue)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                    }

                    // ⚠️ DEBUG ONLY – Test Push Notification (5 seconds)
                    Button {
                        NotificationService.shared.requestPermission()
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                            NotificationService.shared.scheduleTestNotification()
                        }
                    } label: {
                        HStack {
                            Image(systemName: "bell.fill")
                            Text("Push-Benachrichtigung testen (5 Sek.)")
                        }
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(Color.green.opacity(0.8))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                }

            }
            .padding(.horizontal, 20)
            .padding(.top, 20)
            .padding(.bottom, 100)
        }
        .background(BackgroundView())
        .navigationBarHidden(true)
        .onAppear {
            checkPermissions()
        }
        }
    }

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Einstellungen")
                .font(.system(size: 32, weight: .bold))
                .foregroundColor(Color("DarkGreen"))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // Permission row with icon, title, and status
    private func permissionRow(icon: String, title: String, status: String) -> some View {
        HStack {
            Image(systemName: icon)
                .font(.system(size: 15))
                .foregroundColor(Color("HTWGreen"))
                .frame(width: 28)
            Text(title)
            Spacer()
            Text(status)
                .font(.system(size: 14))
                .foregroundColor(status == "Erlaubt" ? Color("HTWGreen") : .red)
        }
        .padding()
    }

    // Check current permission states
    private func checkPermissions() {
        // Camera
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized: cameraStatus = "Erlaubt"
        case .denied, .restricted: cameraStatus = "Verweigert"
        case .notDetermined: cameraStatus = "Nicht angefragt"
        @unknown default: cameraStatus = "Unbekannt"
        }

        // Photos
        switch PHPhotoLibrary.authorizationStatus(for: .readWrite) {
        case .authorized, .limited: photosStatus = "Erlaubt"
        case .denied, .restricted: photosStatus = "Verweigert"
        case .notDetermined: photosStatus = "Nicht angefragt"
        @unknown default: photosStatus = "Unbekannt"
        }

        // Location
        let locationManager = CLLocationManager()
        switch locationManager.authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways: locationStatus = "Erlaubt"
        case .denied, .restricted: locationStatus = "Verweigert"
        case .notDetermined: locationStatus = "Nicht angefragt"
        @unknown default: locationStatus = "Unbekannt"
        }

        // Calendar
        switch EKEventStore.authorizationStatus(for: .event) {
        case .fullAccess, .writeOnly: calendarStatus = "Erlaubt"
        case .denied, .restricted: calendarStatus = "Verweigert"
        case .notDetermined: calendarStatus = "Nicht angefragt"
        @unknown default: calendarStatus = "Unbekannt"
        }
    }
}

#Preview {
    SettingsView()
}
