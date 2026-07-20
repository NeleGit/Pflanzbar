//
//  AddPlantView.swift
//  PlantCare
//
//  Created by Omid Mohammad on 19.06.26.
//

import SwiftUI

// Form view to add a plant to the collection
struct AddPlantView: View {
    // Plant data from scan/search
    let plantName: String
    let scientificName: String
    let imageURL: String?
    var maxLux: Int?
    var minLux: Int?
    var maxSoilMoist: Int?
    var minTemp: Int?
    var maxTemp: Int?
    var minHumidity: Int?
    var maxHumidity: Int?
    var minSoilEc: Int?
    var maxSoilEc: Int?
    var family: String?
    var commonNames: [String]?
    var confidence: Double?
    var wikiDescription: String?
    var cultivationText: String?
    var wikiURL: String?

    // Form inputs
    @State private var nickname: String = ""
    @State private var selectedRoom: String = ""
    @State private var potType: String = ""
    @State private var potDiameter: String = ""
    @State private var notes: String = ""
    // Success message
    @State private var showSuccess: Bool = false
    // New room creation
    @State private var showNewRoomAlert: Bool = false
    @State private var newRoomName: String = ""
    // Validation error
    @State private var showRoomError: Bool = false

    // Storage
    @ObservedObject var storage: PlantStorageService
    var dismissAfterSave: Bool = false
    var onSaveComplete: (() -> Void)? = nil

    // Dismiss
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                    // Plant info header (image + name + care indicators)
                    plantHeader

                    // Form fields
                    VStack(alignment: .leading, spacing: 18) {
                        // Nickname
                        formField(title: "Pflanzenname (Optional)", placeholder: "z.B. Wohnzimmer-Monstera", text: $nickname, maxChars: 30)

                        // Room dropdown
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Standort")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(Color("DarkGreen").opacity(0.7))

                            Menu {
                                // Existing rooms
                                ForEach(storage.rooms, id: \.self) { room in
                                    Button(room) {
                                        selectedRoom = room
                                        showRoomError = false
                                    }
                                }

                                Divider()

                                // Create new room option
                                Button {
                                    showNewRoomAlert = true
                                } label: {
                                    Label("Neuen Raum erstellen", systemImage: "plus")
                                }
                            } label: {
                                HStack {
                                    Text(selectedRoom.isEmpty ? "Wähle einen Standort" : selectedRoom)
                                        .foregroundColor(selectedRoom.isEmpty ? Color("DarkGreen").opacity(0.4) : Color("DarkGreen"))
                                    Spacer()
                                    Image(systemName: "chevron.down")
                                        .font(.system(size: 12))
                                        .foregroundColor(Color("DarkGreen").opacity(0.4))
                                }
                                .padding(12)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .glassBox(cornerRadius: 10)
                            }

                            // Error message
                            if showRoomError {
                                Text("⚠️ Bitte wähle einen Standort aus")
                                    .font(.system(size: 12, weight: .medium))
                                    .foregroundColor(.red)
                            }
                        }

                        // Pot type
                        formField(title: "Übertopf (Optional)", placeholder: "z.B. Keramiktopf", text: $potType, maxChars: 30)

                        // Pot diameter
                        HStack(spacing: 8) {
                            Image(systemName: "circle.dashed")
                                .foregroundColor(Color("DarkGreen").opacity(0.5))
                            TextField("Durchmesser in cm", text: $potDiameter)
                                .keyboardType(.numberPad)
                        }
                        .padding(12)
                        .glassBox(cornerRadius: 10)

                        // Notes
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text("Notizen (Optional)")
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(Color("DarkGreen").opacity(0.7))
                                Spacer()
                                Text("\(notes.count)/100")
                                    .font(.system(size: 12))
                                    .foregroundColor(Color("DarkGreen").opacity(0.4))
                            }

                            TextField("Eigene Notizen zur Pflanze...", text: $notes, axis: .vertical)
                                .lineLimit(3...5)
                                .onChange(of: notes) { _, newValue in
                                    if newValue.count > 100 {
                                        notes = String(newValue.prefix(100))
                                    }
                                }
                                .padding(12)
                                .glassBox(cornerRadius: 10)
                        }
                    }

                    // Save button
                    Button {
                        savePlant()
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "leaf.fill")
                            Text("Zur Sammlung hinzufügen")
                        }
                        .font(.system(size: 17, weight: .bold))
                        .foregroundColor(Color("HTWGreen"))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Color("HTWGreen").opacity(0.2))
                        .clipShape(Capsule())
                    }
                    .padding(.top, 8)
                }
            .padding(24)
            .padding(.bottom, 40)
        }
        .background(Color("Sand").ignoresSafeArea())
        .navigationTitle("Pflanze hinzufügen")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Fertig") {
                    // Dismiss keyboard
                    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                }
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(Color("HTWGreen"))
            }
        }
        .alert("Neuen Raum erstellen", isPresented: $showNewRoomAlert) {
            TextField("Raumname", text: $newRoomName)
            Button("Erstellen") {
                if !newRoomName.isEmpty {
                    storage.addRoom(newRoomName)
                    selectedRoom = newRoomName
                    newRoomName = ""
                }
            }
            Button("Abbrechen", role: .cancel) { newRoomName = "" }
        }
        .overlay {
            if showSuccess {
                VStack(spacing: 16) {
                    Spacer()

                    Text("🌱")
                        .font(.system(size: 60))
                    Text("Willkommen im Dschungel!")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(Color("DarkGreen"))
                    Text("\(plantName) wurde hinzugefügt")
                        .font(.system(size: 15))
                        .foregroundColor(Color("DarkGreen").opacity(0.7))

                    Spacer()

                    // Action buttons
                    VStack(spacing: 10) {
                        Button {
                            // Go back to scanner – dismiss all sheets
                            NotificationCenter.default.post(name: .dismissAllSheets, object: nil)
                        } label: {
                            Label("Weitere Pflanze scannen", systemImage: "camera.fill")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(Color("HTWGreen"))
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        }

                        Button {
                            // Navigate to collection tab – dismiss all sheets first
                            NotificationCenter.default.post(name: .switchToTab, object: 3)
                            NotificationCenter.default.post(name: .dismissAllSheets, object: nil)
                        } label: {
                            Label("Zur Sammlung", systemImage: "leaf.fill")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(Color("DarkGreen"))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(Color("DarkGreen").opacity(0.08))
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                    }
                    .padding(.horizontal, 30)
                    .padding(.bottom, 40)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color("Sand").opacity(0.97))
                .transition(.opacity)
                .animation(.easeIn, value: showSuccess)
            }
        }
    }

    // MARK: - Plant Header

    private var plantHeader: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 14) {
                // Plant image (larger)
                if let imageURL = imageURL, let url = URL(string: imageURL) {
                    AsyncImage(url: url) { image in
                        image
                            .resizable()
                            .scaledToFill()
                            .frame(width: 90, height: 90)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    } placeholder: {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color("HTWGreen").opacity(0.1))
                            .frame(width: 90, height: 90)
                            .overlay(ProgressView())
                    }
                } else {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color("HTWGreen").opacity(0.1))
                        .frame(width: 90, height: 90)
                        .overlay(
                            Image(systemName: "leaf.fill")
                                .font(.system(size: 30))
                                .foregroundColor(Color("HTWGreen").opacity(0.4))
                        )
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(plantName)
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(Color("DarkGreen"))
                    Text(scientificName)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(Color("DarkGreen").opacity(0.6))
                        .italic()

                    // Care indicators row
                    HStack(spacing: 10) {
                        if let maxLux = maxLux {
                            careIndicator(icon: "sun.max.fill", color: .orange, level: lightLevel(maxLux: maxLux))
                        }
                        if let maxSoilMoist = maxSoilMoist {
                            careIndicator(icon: "drop.fill", color: .blue, level: waterLevel(maxSoilMoist: maxSoilMoist))
                        }
                        if let maxHumidity = maxHumidity {
                            careIndicator(icon: "humidity.fill", color: .cyan, level: humidLevel(maxHumidity: maxHumidity))
                        }
                        if minTemp != nil {
                            careIndicator(icon: "thermometer.medium", color: .red, level: 3)
                        }
                    }
                    .padding(.top, 4)
                }
            }
        }
        .padding(14)
        .glassBox()
    }

    // Small care indicator with icon and dots
    private func careIndicator(icon: String, color: Color, level: Int) -> some View {
        HStack(spacing: 2) {
            Image(systemName: icon)
                .font(.system(size: 12))
                .foregroundColor(color)
            HStack(spacing: 2) {
                ForEach(1...5, id: \.self) { i in
                    Circle()
                        .fill(i <= level ? color : color.opacity(0.2))
                        .frame(width: 5, height: 5)
                }
            }
        }
    }

    // Level calculations for indicators
    private func lightLevel(maxLux: Int) -> Int {
        switch maxLux {
        case 0..<2500: return 1
        case 2500..<8000: return 2
        case 8000..<15000: return 3
        case 15000..<25000: return 4
        default: return 5
        }
    }

    private func waterLevel(maxSoilMoist: Int) -> Int {
        switch maxSoilMoist {
        case 0..<20: return 1
        case 20..<35: return 2
        case 35..<50: return 3
        case 50..<65: return 4
        default: return 5
        }
    }

    private func humidLevel(maxHumidity: Int) -> Int {
        switch maxHumidity {
        case 0..<30: return 1
        case 30..<50: return 2
        case 50..<65: return 3
        case 65..<80: return 4
        default: return 5
        }
    }

    // MARK: - Form Field

    private func formField(title: String, placeholder: String, text: Binding<String>, maxChars: Int) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(title)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(Color("DarkGreen").opacity(0.7))
                Spacer()
                Text("\(text.wrappedValue.count)/\(maxChars)")
                    .font(.system(size: 12))
                    .foregroundColor(Color("DarkGreen").opacity(0.4))
            }

            TextField(placeholder, text: text)
                .onChange(of: text.wrappedValue) { _, newValue in
                    if newValue.count > maxChars {
                        text.wrappedValue = String(newValue.prefix(maxChars))
                    }
                }
                .padding(12)
                .glassBox(cornerRadius: 10)
        }
    }

    // MARK: - Save

    private func savePlant() {
        showRoomError = false

        let plant = SavedPlantData(
            name: plantName,
            scientificName: scientificName,
            nickname: nickname.isEmpty ? nil : nickname,
            room: selectedRoom.isEmpty ? nil : selectedRoom,
            potType: potType.isEmpty ? nil : potType,
            potDiameter: potDiameter.isEmpty ? nil : potDiameter,
            notes: notes.isEmpty ? nil : notes,
            imageURL: imageURL,
            maxLux: maxLux,
            minLux: minLux,
            maxSoilMoist: maxSoilMoist,
            minTemp: minTemp,
            maxTemp: maxTemp,
            minHumidity: minHumidity,
            maxHumidity: maxHumidity,
            minSoilEc: minSoilEc,
            maxSoilEc: maxSoilEc,
            family: family,
            commonNames: commonNames,
            confidence: confidence,
            wikiDescription: wikiDescription,
            cultivationText: cultivationText,
            wikiURL: wikiURL,
            lastWatered: Date(),
            wateringIntervalDays: nil,
            addedAt: Date()
        )

        storage.addPlant(plant)
        onSaveComplete?()

        if dismissAfterSave {
            dismiss()
        } else {
            showSuccess = true
        }
    }
}

#Preview {
    AddPlantView(
        plantName: "Monstera",
        scientificName: "Monstera deliciosa",
        imageURL: nil,
        storage: PlantStorageService()
    )
}
