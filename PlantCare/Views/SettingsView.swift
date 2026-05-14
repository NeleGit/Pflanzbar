//
//  SettingsView.swift
//  PlantCare
//
//  Created by Omid Mohammad on 13.05.26.
//

import SwiftUI

// Settings screen: App preferences and user profile
struct SettingsView: View {
    // Toggle state for notifications
    @State private var notificationsEnabled: Bool = true
    // Default reminder time
    @State private var reminderTime: Date = Date()
    // Controls the "delete all" confirmation popup
    @State private var showDeleteAlert: Bool = false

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

                // Section 2: About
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

                // Section 3: Data / Security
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
        .alert("Alle Daten löschen?", isPresented: $showDeleteAlert) {
            Button("Abbrechen", role: .cancel) { }
            Button("Löschen", role: .destructive) {
                // TODO: Delete all SwiftData entries later
            }
        } message: {
            Text("Alle Pflanzen und Einstellungen werden unwiderruflich gelöscht.")
        }
    }
}

#Preview {
    SettingsView()
}
