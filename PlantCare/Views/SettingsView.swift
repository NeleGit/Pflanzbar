//
//  SettingsView.swift
//  PlantCare
//
//  Created by Omid Mohammad on 13.05.26.
//

import SwiftUI
import AVFoundation
import Photos
import CoreLocation
import EventKit

// Settings screen: App preferences and user profile
struct SettingsView: View {
    // Toggle state for notifications
    @State private var notificationsEnabled: Bool = true
    // Default reminder time
    @State private var reminderTime: Date = Date()
    // Controls the "delete all" confirmation popup
    @State private var showDeleteAlert: Bool = false
    // Permission states
    @State private var cameraStatus: String = "..."
    @State private var photosStatus: String = "..."
    @State private var locationStatus: String = "..."
    @State private var calendarStatus: String = "..."

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Section 1: Notifications
                VStack(alignment: .leading, spacing: 12) {
                    Text("Benachrichtigungen")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.gray)
                        .textCase(.uppercase)

                    VStack(spacing: 0) {
                        Toggle("Gieß-Erinnerungen", isOn: $notificationsEnabled)
                            .tint(Color("HTWGreen"))
                            .padding()

                        if notificationsEnabled {
                            Divider()
                            DatePicker("Standard-Uhrzeit", selection: $reminderTime, displayedComponents: .hourAndMinute)
                                .padding()
                        }
                    }
                    .background(Color.white.opacity(0.6))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }

                // Section 2: Permissions
                VStack(alignment: .leading, spacing: 12) {
                    Text("Berechtigungen")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.gray)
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
                    .background(Color.white.opacity(0.6))
                    .clipShape(RoundedRectangle(cornerRadius: 10))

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
                        .background(Color("HTWGreen").opacity(0.1))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                }

                // Section 3: About
                VStack(alignment: .leading, spacing: 12) {
                    Text("Über")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.gray)
                        .textCase(.uppercase)

                    VStack(spacing: 0) {
                        HStack {
                            Text("App")
                            Spacer()
                            Text("Pflanzbar")
                                .foregroundColor(.gray)
                        }
                        .padding()

                        Divider()

                        HStack {
                            Text("Team")
                            Spacer()
                            Text("HTW Berlin – IMI")
                                .foregroundColor(.gray)
                        }
                        .padding()

                        Divider()

                        HStack {
                            Text("Version")
                            Spacer()
                            Text("1.0.0")
                                .foregroundColor(.gray)
                        }
                        .padding()
                    }
                    .background(Color.white.opacity(0.6))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }

                // Section 4: Data / Security
                VStack(alignment: .leading, spacing: 12) {
                    Text("Sicherheit")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.gray)
                        .textCase(.uppercase)

                    Button(role: .destructive) {
                        showDeleteAlert = true
                    } label: {
                        HStack {
                            Image(systemName: "trash")
                            Text("Alle Daten löschen")
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding()
                    }
                    .background(Color.white.opacity(0.6))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 120)
            .padding(.bottom, 100)
        }
        .background(BackgroundView())
        .onAppear {
            checkPermissions()
        }
        .alert("Alle Daten löschen?", isPresented: $showDeleteAlert) {
            Button("Abbrechen", role: .cancel) { }
            Button("Löschen", role: .destructive) {
                // TODO: Delete all SwiftData entries later
            }
        } message: {
            Text("Alle Pflanzen und Einstellungen werden unwiderruflich gelöscht.")
        }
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
