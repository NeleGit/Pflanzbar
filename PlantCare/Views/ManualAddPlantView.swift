//
//  ManualAddPlantView.swift
//  PlantCare
//
//  Created by Omid Mohammad on 02.07.26.
//

import SwiftUI
import PhotosUI

// Manually add a plant without API (user enters all data)
struct ManualAddPlantView: View {
    @EnvironmentObject var plantStorage: PlantStorageService
    @Environment(\.dismiss) private var dismiss

    // Form fields
    @State private var plantName: String = ""
    @State private var scientificName: String = ""
    @State private var nickname: String = ""
    @State private var selectedRoom: String = ""
    @State private var wateringInterval: Int = 7
    @State private var potType: String = ""
    @State private var potDiameter: String = ""
    @State private var notes: String = ""

    // Image
    @State private var selectedImage: UIImage?
    @State private var showImagePicker: Bool = false
    @State private var showCamera: Bool = false

    // Success
    @State private var showSuccess: Bool = false

    // Validation
    @State private var showNameError: Bool = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {

                    // Plant image picker
                    imageSection

                    // Name (required)
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Pflanzenname *")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(Color("DarkGreen").opacity(0.7))
                        TextField("z.B. Monstera", text: $plantName)
                            .padding(12)
                            .glassBox(cornerRadius: 10)
                        if showNameError {
                            Text("⚠️ Bitte gib einen Namen ein")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(.red)
                        }
                    }

                    // Scientific name (optional)
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Botanischer Name (Optional)")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(Color("DarkGreen").opacity(0.7))
                        TextField("z.B. Monstera deliciosa", text: $scientificName)
                            .padding(12)
                            .glassBox(cornerRadius: 10)
                    }

                    // Nickname (optional)
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Spitzname (Optional)")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(Color("DarkGreen").opacity(0.7))
                        TextField("z.B. Monsti", text: $nickname)
                            .padding(12)
                            .glassBox(cornerRadius: 10)
                    }

                    // Room
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Standort (Optional)")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(Color("DarkGreen").opacity(0.7))
                        Menu {
                            ForEach(plantStorage.rooms, id: \.self) { room in
                                Button(room) { selectedRoom = room }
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
                            .glassBox(cornerRadius: 10)
                        }
                    }

                    // Watering interval
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Gießintervall")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(Color("DarkGreen").opacity(0.7))
                        HStack {
                            Text("Alle")
                                .foregroundColor(Color("DarkGreen"))
                            Picker("", selection: $wateringInterval) {
                                ForEach([2, 3, 4, 5, 6, 7, 10, 14, 21, 30], id: \.self) { days in
                                    Text("\(days)").tag(days)
                                }
                            }
                            .pickerStyle(.menu)
                            .tint(Color("HTWGreen"))
                            Text("Tage")
                                .foregroundColor(Color("DarkGreen"))
                        }
                        .padding(12)
                        .glassBox(cornerRadius: 10)
                    }

                    // Pot type
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Übertopf (Optional)")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(Color("DarkGreen").opacity(0.7))
                        TextField("z.B. Keramiktopf", text: $potType)
                            .padding(12)
                            .glassBox(cornerRadius: 10)
                    }

                    // Notes
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Notizen (Optional)")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(Color("DarkGreen").opacity(0.7))
                        TextField("Eigene Notizen...", text: $notes, axis: .vertical)
                            .lineLimit(3...5)
                            .padding(12)
                            .glassBox(cornerRadius: 10)
                    }

                    // Save button
                    Button {
                        savePlant()
                    } label: {
                        Text("Pflanze speichern")
                            .font(.system(size: 17, weight: .bold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color("HTWGreen"))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .padding(.top, 8)
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                .padding(.bottom, 100)
            }
            .background(Color("Sand").ignoresSafeArea())
            .navigationTitle("Pflanze hinzufügen")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Abbrechen") { dismiss() }
                        .foregroundColor(Color("HTWGreen"))
                }
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Fertig") {
                        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                    }
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(Color("HTWGreen"))
                }
            }
            .sheet(isPresented: $showImagePicker) {
                PhotoPicker(image: $selectedImage)
            }
            .fullScreenCover(isPresented: $showCamera) {
                CameraImagePicker(image: $selectedImage)
            }
            .overlay {
                if showSuccess {
                    VStack(spacing: 16) {
                        Spacer()
                        Text("🌱")
                            .font(.system(size: 60))
                        Text("Pflanze gespeichert!")
                            .font(.system(size: 22, weight: .bold))
                            .foregroundColor(Color("DarkGreen"))
                        Spacer()
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color("Sand").opacity(0.97))
                    .transition(.opacity)
                }
            }
        }
    }

    // MARK: - Image Section

    private var imageSection: some View {
        VStack(spacing: 10) {
            if let image = selectedImage {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(height: 180)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
            } else {
                RoundedRectangle(cornerRadius: 14)
                    .fill(Color("HTWGreen").opacity(0.06))
                    .frame(height: 180)
                    .overlay(
                        VStack(spacing: 8) {
                            Image(systemName: "camera.fill")
                                .font(.system(size: 30))
                                .foregroundColor(Color("HTWGreen").opacity(0.4))
                            Text("Foto hinzufügen")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(Color("DarkGreen").opacity(0.5))
                        }
                    )
            }

            HStack(spacing: 12) {
                Button {
                    showCamera = true
                } label: {
                    Label("Kamera", systemImage: "camera")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(Color("HTWGreen"))
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(Color("HTWGreen").opacity(0.1))
                        .clipShape(Capsule())
                }

                Button {
                    showImagePicker = true
                } label: {
                    Label("Mediathek", systemImage: "photo")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(Color("DarkGreen"))
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(Color("DarkGreen").opacity(0.06))
                        .clipShape(Capsule())
                }

                if selectedImage != nil {
                    Button {
                        selectedImage = nil
                    } label: {
                        Label("Entfernen", systemImage: "xmark")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(.red)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(Color.red.opacity(0.08))
                            .clipShape(Capsule())
                    }
                }
            }
        }
    }

    // MARK: - Save

    private func savePlant() {
        guard !plantName.isEmpty else {
            showNameError = true
            return
        }
        showNameError = false

        let plant = SavedPlantData(
            name: plantName,
            scientificName: scientificName.isEmpty ? plantName : scientificName,
            nickname: nickname.isEmpty ? nil : nickname,
            room: selectedRoom.isEmpty ? nil : selectedRoom,
            potType: potType.isEmpty ? nil : potType,
            potDiameter: nil,
            notes: notes.isEmpty ? nil : notes,
            imageURL: nil,
            lastWatered: Date(),
            wateringIntervalDays: wateringInterval,
            addedAt: Date()
        )

        plantStorage.addPlant(plant)

        // Save local image if selected
        if let image = selectedImage {
            plantStorage.saveUserPhoto(image, for: plant.id)
        }

        showSuccess = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            dismiss()
        }
    }
}

#Preview {
    ManualAddPlantView()
        .environmentObject(PlantStorageService())
}
