//
//  PlantDetailSheet.swift
//  PlantCare
//
//  Created by Omid Mohammad on 20.06.26.
//

import SwiftUI
import PhotosUI

// Detail view for a saved plant – shows care schedule and plant profile
struct PlantDetailSheet: View {
    let plant: SavedPlantData
    @EnvironmentObject var plantStorage: PlantStorageService
    @Environment(\.dismiss) private var dismiss
    @State private var isEditing: Bool = false
    @State private var showImagePicker: Bool = false
    @State private var showCamera: Bool = false
    @State private var showImageSourceSheet: Bool = false
    @State private var selectedImage: UIImage?
    @State private var showPlantCard: Bool = false
    @State private var showShareSheet: Bool = false
    @State private var shareItems: [Any] = []

    // Live plant data (updates immediately after save)
    private var currentPlant: SavedPlantData {
        plantStorage.plants.first(where: { $0.id == plant.id }) ?? plant
    }

    // Editable fields
    @State private var editNickname: String = ""
    @State private var editRoom: String = ""
    @State private var editPotType: String = ""
    @State private var editPotDiameter: String = ""
    @State private var editNotes: String = ""
    @State private var editPetFriendly: String = ""

    var body: some View {
        NavigationStack {
            ZStack(alignment: .top) {
                // Scrollable content
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {
                        // Header: Image + Name + Room + Date
                        headerSection

                        // Content
                        VStack(alignment: .leading, spacing: 24) {
                            // "Aufgaben" Section
                            todaySection

                            // "Pflanzenkarte" Button
                            plantCardSection

                            // "Teilen & Exportieren" Section
                            exportSection

                            // "Pflanzen-Steckbrief" Section
                            profileSection
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 20)
                        .padding(.bottom, 100)
                    }
                }
                .background(Color("Sand").ignoresSafeArea())

                // Fixed top bar with buttons
                HStack {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(Color("DarkGreen"))
                            .frame(width: 36, height: 36)
                            .background(.ultraThinMaterial)
                            .clipShape(Circle())
                    }

                    Spacer()

                    // Edit/Save button
                    Button {
                        if isEditing {
                            saveEdits()
                        }
                        withAnimation { isEditing.toggle() }
                    } label: {
                        if isEditing {
                            Text("Fertig")
                                .font(.system(size: 15, weight: .bold))
                                .foregroundColor(Color("HTWGreen"))
                                .padding(.horizontal, 14)
                                .padding(.vertical, 8)
                                .background(.ultraThinMaterial)
                                .overlay(
                                    Capsule()
                                        .fill(Color.white.opacity(0.2))
                                )
                                .clipShape(Capsule())
                        } else {
                            Image(systemName: "pencil")
                                .font(.system(size: 15, weight: .bold))
                                .foregroundColor(Color("DarkGreen"))
                                .frame(width: 36, height: 36)
                                .background(.ultraThinMaterial)
                                .clipShape(Circle())
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 54)
            }
            .navigationBarHidden(true)
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Fertig") {
                        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                    }
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(Color("HTWGreen"))
                }
            }
        }
        .onAppear {
            editNickname = plant.nickname ?? ""
            editRoom = plant.room ?? ""
            editPotType = plant.potType ?? ""
            editPotDiameter = plant.potDiameter ?? ""
            editNotes = plant.notes ?? ""
            editPetFriendly = plant.petFriendly ?? ""
        }
        .sheet(isPresented: $showImagePicker) {
            PhotoPicker(image: $selectedImage)
                .onDisappear { saveSelectedImage() }
        }
        .fullScreenCover(isPresented: $showCamera) {
            CameraImagePicker(image: $selectedImage)
                .onDisappear { saveSelectedImage() }
        }
    }

    private func saveSelectedImage() {
        guard let image = selectedImage else { return }
        plantStorage.saveUserPhoto(image, for: plant.id)
        selectedImage = nil
    }

    private func removeLocalPhoto() {
        if let path = currentPlant.localImagePath {
            let url = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appendingPathComponent(path)
            try? FileManager.default.removeItem(at: url)
        }
        if let index = plantStorage.plants.firstIndex(where: { $0.id == plant.id }) {
            plantStorage.plants[index].localImagePath = nil
            plantStorage.savePlants()
        }
    }

    // MARK: - Header

    private var headerSection: some View {
        ZStack(alignment: .bottomLeading) {
            // Plant image: Local photo > API image > Placeholder
            if let localImage = plantStorage.loadUserPhoto(for: currentPlant) {
                Image(uiImage: localImage)
                    .resizable()
                    .scaledToFill()
                    .frame(height: 280)
                    .clipped()
            } else if let imageURL = currentPlant.imageURL, let url = URL(string: imageURL) {
                AsyncImage(url: url) { image in
                    image
                        .resizable()
                        .scaledToFill()
                        .frame(height: 280)
                        .clipped()
                } placeholder: {
                    Color("HTWGreen").opacity(0.1)
                        .frame(height: 280)
                        .overlay(ProgressView())
                }
            } else {
                Color("DarkGreen").opacity(0.3)
                    .frame(height: 280)
                    .overlay(
                        Image(systemName: "leaf.fill")
                            .font(.system(size: 50))
                            .foregroundColor(.white.opacity(0.4))
                    )
            }

            // Camera icon overlay (bottom-right of image)
            VStack {
                Spacer()
                HStack {
                    Spacer()
                    Menu {
                        Button {
                            showCamera = true
                        } label: {
                            Label("Foto aufnehmen", systemImage: "camera")
                        }
                        Button {
                            showImagePicker = true
                        } label: {
                            Label("Aus Mediathek", systemImage: "photo.on.rectangle")
                        }
                        if currentPlant.localImagePath != nil {
                            Divider()
                            Button(role: .destructive) {
                                removeLocalPhoto()
                            } label: {
                                Label("Foto entfernen", systemImage: "trash")
                            }
                        }
                    } label: {
                        Image(systemName: "camera.fill")
                            .font(.system(size: 14))
                            .foregroundColor(.white)
                            .frame(width: 36, height: 36)
                            .background(Color.black.opacity(0.5))
                            .clipShape(Circle())
                    }
                    .padding(.trailing, 16)
                    .padding(.bottom, 50)
                }
            }
            .frame(height: 280)

            // Dark gradient overlay for text readability
            LinearGradient(
                colors: [.clear, .black.opacity(0.6)],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: 140)
            .frame(maxHeight: .infinity, alignment: .bottom)
            .allowsHitTesting(false)

            // Plant name and info
            VStack(alignment: .leading, spacing: 4) {
                Text(currentPlant.displayName)
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.white)
                    .shadow(color: .black.opacity(0.5), radius: 4, x: 0, y: 2)

                Text("\(currentPlant.room ?? "Kein Raum") • gescannt am \(formattedDate)")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white.opacity(0.9))
                    .shadow(color: .black.opacity(0.5), radius: 4, x: 0, y: 2)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 16)
        }
        .frame(height: 280)
    }

    // MARK: - Aufgaben Section

    private var todaySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Aufgaben")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(Color("DarkGreen"))

            // Watering
            careActionRow(
                icon: "drop.fill",
                iconColor: currentPlant.isWateringDue ? .red : .blue,
                title: "Nächste Wässerung",
                subtitle: currentPlant.wateringStatusLabel,
                urgent: currentPlant.isWateringDue
            )

            // Fertilizing
            careActionRow(
                icon: "leaf.fill",
                iconColor: Color("HTWGreen"),
                title: "Nächstes Mal düngen",
                subtitle: currentPlant.lastFertilized != nil ? "Zuletzt: \(formattedDate(currentPlant.lastFertilized!))" : "Noch nie",
                urgent: false
            )

            // Dusting
            careActionRow(
                icon: "sparkles",
                iconColor: .orange,
                title: "Blatt abstauben",
                subtitle: currentPlant.lastDusted != nil ? "Zuletzt: \(formattedDate(currentPlant.lastDusted!))" : "Noch nie",
                urgent: false
            )

            // Action buttons
            HStack(spacing: 10) {
                // Water now button
                Button {
                    plantStorage.waterPlant(id: plant.id)
                } label: {
                    Label("Gießen", systemImage: "drop.fill")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Color("HTWGreen"))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(.ultraThinMaterial)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .fill(Color.white.opacity(0.2))
                        )
                }

                // Fertilize now button
                Button {
                    plantStorage.fertilizePlant(id: plant.id)
                } label: {
                    Label("Düngen", systemImage: "leaf.fill")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Color("HTWGreen"))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(.ultraThinMaterial)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .fill(Color.white.opacity(0.2))
                        )
                }

                // Dust now button
                Button {
                    plantStorage.dustPlant(id: plant.id)
                } label: {
                    Label("Abstauben", systemImage: "sparkles")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Color("HTWGreen"))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(.ultraThinMaterial)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .fill(Color.white.opacity(0.2))
                        )
                }
            }
        }
    }

    private func careActionRow(icon: String, iconColor: Color, title: String, subtitle: String, urgent: Bool) -> some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundColor(iconColor)
                .frame(width: 40, height: 40)
                .background(iconColor.opacity(0.12))
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(Color("DarkGreen"))
                Text(subtitle)
                    .font(.system(size: 13))
                    .foregroundColor(urgent ? .red : Color("DarkGreen").opacity(0.5))
            }

            Spacer()
        }
        .padding(14)
        .glassBox(cornerRadius: 12)
    }

    // MARK: - Pflanzenkarte Section

    private var plantCardSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Pflanzenkarte")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(Color("DarkGreen"))

            Button {
                showPlantCard = true
            } label: {
                HStack(spacing: 14) {
                    Image(systemName: "doc.text.magnifyingglass")
                        .font(.system(size: 20))
                        .foregroundColor(Color("HTWGreen"))
                        .frame(width: 40, height: 40)
                        .background(Color("HTWGreen").opacity(0.12))
                        .clipShape(Circle())

                    VStack(alignment: .leading, spacing: 2) {
                        Text("Detaillierte Pflanzeninfos")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(Color("DarkGreen"))
                        Text("Pflegewerte, Beschreibung & Tipps")
                            .font(.system(size: 13))
                            .foregroundColor(Color("DarkGreen").opacity(0.5))
                    }

                    Spacer()

                    Image(systemName: "chevron.right")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Color("DarkGreen").opacity(0.4))
                }
                .padding(14)
                .glassBox(cornerRadius: 12)
            }
            .buttonStyle(.plain)
        }
        .sheet(isPresented: $showPlantCard) {
            NavigationStack {
                PlantCardView(
                    plantName: currentPlant.name,
                    scientificName: currentPlant.scientificName,
                    imageURL: currentPlant.imageURL,
                    description: currentPlant.wikiDescription ?? "",
                    cultivationText: currentPlant.cultivationText,
                    wikiURL: currentPlant.wikiURL,
                    minLux: currentPlant.minLux,
                    maxLux: currentPlant.maxLux,
                    minTemp: currentPlant.minTemp,
                    maxTemp: currentPlant.maxTemp,
                    minHumidity: currentPlant.minHumidity,
                    maxHumidity: currentPlant.maxHumidity,
                    maxSoilMoist: currentPlant.maxSoilMoist,
                    confidence: currentPlant.confidence,
                    family: currentPlant.family,
                    commonNames: currentPlant.commonNames,
                    minSoilEc: currentPlant.minSoilEc,
                    maxSoilEc: currentPlant.maxSoilEc,
                    hideActions: true
                )
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button {
                            showPlantCard = false
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 24))
                                .foregroundColor(Color("DarkGreen").opacity(0.5))
                        }
                    }
                }
            }
        }
    }

    // MARK: - Export Section

    private var exportSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Teilen & Exportieren")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(Color("DarkGreen"))

            HStack(spacing: 10) {
                // PDF Export
                Button {
                    let pdfData = PlantExportService.generatePDF(for: currentPlant)
                    let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent("\(currentPlant.displayName).pdf")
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
                    if let jsonData = PlantExportService.exportJSON(plant: currentPlant) {
                        let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent("\(currentPlant.displayName).json")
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
        }
    }

    // MARK: - Pflanzen-Steckbrief

    private var profileSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Pflanzen-Steckbrief")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(Color("DarkGreen"))

            VStack(spacing: 0) {
                // Spitzname
                if isEditing {
                    editableRow(icon: "person", title: "Spitzname", text: $editNickname, placeholder: "z.B. Monsti")
                } else {
                    profileRow(icon: "person", title: "Spitzname", value: currentPlant.nickname ?? "Kein Spitzname")
                }
                Divider().padding(.leading, 44)

                // Standort
                if isEditing {
                    editableMenuRow(icon: "location", title: "Standort", selection: $editRoom, options: plantStorage.rooms)
                } else {
                    profileRow(icon: "location", title: "Standort", value: currentPlant.room ?? "–")
                }
                Divider().padding(.leading, 44)

                // Temperatur (read-only, from API)
                if let minTemp = currentPlant.minTemp, let maxTemp = currentPlant.maxTemp {
                    profileRow(icon: "thermometer.medium", title: "Temperatur", value: "\(minTemp) – \(maxTemp) °C")
                    Divider().padding(.leading, 44)
                }

                // Feuchtigkeit (read-only, from API)
                if let humidity = currentPlant.maxHumidity {
                    profileRow(icon: "humidity", title: "Luftfeuchtigkeit", value: humidityLabel(humidity))
                    Divider().padding(.leading, 44)
                }

                // Haustierfreundlich
                if isEditing {
                    editableMenuRow(icon: "pawprint", title: "Haustierfreundlich", selection: $editPetFriendly, options: ["Ungiftig", "Giftig", "Unbekannt"])
                } else {
                    profileRow(icon: "pawprint", title: "Haustierfreundlich", value: currentPlant.petFriendly ?? "Unbekannt")
                }
                Divider().padding(.leading, 44)

                // Topf
                if isEditing {
                    editableRow(icon: "circle.dashed", title: "Topf", text: $editPotType, placeholder: "z.B. Keramiktopf")
                    Divider().padding(.leading, 44)
                    editableRow(icon: "arrow.left.and.right", title: "Durchmesser", text: $editPotDiameter, placeholder: "cm")
                } else {
                    let potText: String = {
                        if let potType = currentPlant.potType, !potType.isEmpty {
                            let diameter = currentPlant.potDiameter ?? ""
                            return diameter.isEmpty ? potType : "\(potType), Ø \(diameter) cm"
                        }
                        return "Unbekannt"
                    }()
                    profileRow(icon: "circle.dashed", title: "Topf", value: potText)
                }
                Divider().padding(.leading, 44)

                // Notizen
                if isEditing {
                    editableRow(icon: "note.text", title: "Notizen", text: $editNotes, placeholder: "Eigene Notizen...")
                } else {
                    profileRow(icon: "note.text", title: "Notizen", value: currentPlant.notes ?? "Keine")
                }
            }
            .padding(4)
            .glassBox(cornerRadius: 12)
        }
    }

    private func profileRow(icon: String, title: String, value: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundColor(Color("HTWGreen"))
                .frame(width: 30)

            Text(title)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(Color("DarkGreen"))

            Spacer()

            Text(value)
                .font(.system(size: 14))
                .foregroundColor(Color("DarkGreen").opacity(0.6))
                .multilineTextAlignment(.trailing)
        }
        .padding(.vertical, 10)
        .padding(.horizontal, 10)
    }

    // Editable text field row (inline edit)
    private func editableRow(icon: String, title: String, text: Binding<String>, placeholder: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundColor(Color("HTWGreen"))
                .frame(width: 30)

            Text(title)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(Color("DarkGreen"))

            Spacer()

            TextField(placeholder, text: text)
                .font(.system(size: 14))
                .foregroundColor(Color("DarkGreen"))
                .multilineTextAlignment(.trailing)
                .frame(maxWidth: 150)
        }
        .padding(.vertical, 10)
        .padding(.horizontal, 10)
    }

    // Editable dropdown row (inline edit)
    private func editableMenuRow(icon: String, title: String, selection: Binding<String>, options: [String]) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundColor(Color("HTWGreen"))
                .frame(width: 30)

            Text(title)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(Color("DarkGreen"))

            Spacer()

            Menu {
                ForEach(options, id: \.self) { option in
                    Button(option) {
                        selection.wrappedValue = option
                    }
                }
            } label: {
                HStack(spacing: 4) {
                    Text(selection.wrappedValue.isEmpty ? "Auswählen" : selection.wrappedValue)
                        .font(.system(size: 14))
                        .foregroundColor(Color("HTWGreen"))
                    Image(systemName: "chevron.down")
                        .font(.system(size: 10))
                        .foregroundColor(Color("HTWGreen"))
                }
            }
        }
        .padding(.vertical, 10)
        .padding(.horizontal, 10)
    }

    // MARK: - Helpers

    private var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd.MM.yy"
        return formatter.string(from: currentPlant.addedAt)
    }

    private func formattedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd.MM.yy"
        return formatter.string(from: date)
    }

    private func humidityLabel(_ value: Int) -> String {
        switch value {
        case 0..<40: return "Trocken"
        case 40..<60: return "Mittel"
        case 60..<80: return "Mittel – Hoch"
        default: return "Hoch"
        }
    }

    // MARK: - Save Edits

    private func saveEdits() {
        var updatedPlant = plant
        updatedPlant.nickname = editNickname.isEmpty ? nil : editNickname
        updatedPlant.room = editRoom.isEmpty ? nil : editRoom
        updatedPlant.potType = editPotType.isEmpty ? nil : editPotType
        updatedPlant.potDiameter = editPotDiameter.isEmpty ? nil : editPotDiameter
        updatedPlant.notes = editNotes.isEmpty ? nil : editNotes
        updatedPlant.petFriendly = editPetFriendly.isEmpty ? nil : editPetFriendly
        plantStorage.updatePlant(updatedPlant)
    }
}


// MARK: - Photo Picker (Mediathek)
struct PhotoPicker: UIViewControllerRepresentable {
    @Binding var image: UIImage?
    @Environment(\.dismiss) private var dismiss

    func makeUIViewController(context: Context) -> PHPickerViewController {
        var config = PHPickerConfiguration()
        config.filter = .images
        config.selectionLimit = 1
        let picker = PHPickerViewController(configuration: config)
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: PHPickerViewController, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    class Coordinator: NSObject, PHPickerViewControllerDelegate {
        let parent: PhotoPicker
        init(_ parent: PhotoPicker) { self.parent = parent }

        func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
            picker.dismiss(animated: true)
            guard let provider = results.first?.itemProvider, provider.canLoadObject(ofClass: UIImage.self) else { return }
            provider.loadObject(ofClass: UIImage.self) { image, _ in
                DispatchQueue.main.async {
                    self.parent.image = image as? UIImage
                }
            }
        }
    }
}

// MARK: - Camera Image Picker
struct CameraImagePicker: UIViewControllerRepresentable {
    @Binding var image: UIImage?
    @Environment(\.dismiss) private var dismiss

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: CameraImagePicker
        init(_ parent: CameraImagePicker) { self.parent = parent }

        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            parent.image = info[.originalImage] as? UIImage
            picker.dismiss(animated: true)
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            picker.dismiss(animated: true)
        }
    }
}


// MARK: - Activity View Controller (Share Sheet)
struct ActivityViewController: UIViewControllerRepresentable {
    let activityItems: [Any]
    var applicationActivities: [UIActivity]? = nil

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: activityItems, applicationActivities: applicationActivities)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

// Helper to present share sheet imperatively (avoids SwiftUI timing issues)
func presentShareSheet(items: [Any]) {
    guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
          let rootVC = windowScene.windows.first?.rootViewController else { return }
    
    // Find the topmost presented controller
    var topVC = rootVC
    while let presented = topVC.presentedViewController {
        topVC = presented
    }
    
    let activityVC = UIActivityViewController(activityItems: items, applicationActivities: nil)
    topVC.present(activityVC, animated: true)
}
