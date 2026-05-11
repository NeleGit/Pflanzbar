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
        List {
            // Section 1: Notifications
            Section("Benachrichtigungen") {
                Toggle("Gieß-Erinnerungen", isOn: $notificationsEnabled)
                    .tint(Color("HTWGreen"))

                if notificationsEnabled {
                    DatePicker("Standard-Uhrzeit", selection: $reminderTime, displayedComponents: .hourAndMinute)
                }
            }
            .listRowBackground(Color.white.opacity(0.0))

            // Section 2: About
            Section("Über") {
                HStack {
                    Text("App")
                    Spacer()
                    Text("Pflanzbar")
                        .foregroundColor(.gray)
                }

                HStack {
                    Text("Team")
                    Spacer()
                    Text("HTW Berlin – IMI")
                        .foregroundColor(.gray)
                }

                HStack {
                    Text("Version")
                    Spacer()
                    Text("1.0.0")
                        .foregroundColor(.gray)
                }
            }
            .listRowBackground(Color.white.opacity(0.0))

            // Section 3: Data / Security
            Section("Sicherheit") {
                Button(role: .destructive) {
                    showDeleteAlert = true
                } label: {
                    HStack {
                        Image(systemName: "trash")
                        Text("Alle Daten löschen")
                    }
                }
            }
            .listRowBackground(Color.white.opacity(0.0))
        }
        .scrollContentBackground(.hidden)
        .padding(.top, 150)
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
