//
//  PlanView.swift
//  PlantCare
//
//  Created by Omid Mohammad on 11.05.26.
//

import SwiftData
import SwiftUI
import TipKit

// Collection screen: Shows saved plants grouped by room
struct PlanView: View {
    var onScanRequested: () -> Void = { }
    @EnvironmentObject var plantStorage: PlantStorageService
    private let collectionTip = CollectionTip()

    // Add room alert
    @State private var showAddRoom: Bool = false
    @State private var newRoomName: String = ""
    @State private var isEditMode: Bool = false
    @State private var showManualAddPlant: Bool = false
    @State private var selectedPlant: SavedPlantData? = nil
    @State private var plantToDelete: SavedPlantData? = nil
    @State private var showDeleteConfirmation: Bool = false
    @State private var roomToDelete: String? = nil
    @State private var showDeleteRoomConfirmation: Bool = false
    @State private var deleteRoomButtonEnabled: Bool = false

    // Track which rooms are expanded
    @State private var expandedRooms: Set<String> = []

    // Show ALL rooms (including empty ones and "Sonstige" for unassigned plants)
    private var allRooms: [String] {
        var rooms = Set(plantStorage.rooms)
        for plant in plantStorage.plants {
            if let room = plant.room, !room.isEmpty {
                rooms.insert(room)
            }
        }
        // Add "Sonstige" if there are plants without a room
        let hasUnassigned = plantStorage.plants.contains { $0.room == nil || $0.room?.isEmpty == true }
        if hasUnassigned {
            rooms.insert("Sonstige")
        }
        return rooms.sorted()
    }

    var body: some View {
        ZStack {
            BackgroundView()

            VStack(spacing: 0) {
                // Header – always visible
                headerSection
                    .popoverTip(collectionTip)
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                    .padding(.bottom, 12)

                if plantStorage.plants.isEmpty {
                    emptyCollectionState
                } else {

                    // List with rooms (collapsible)
                    List {
                        ForEach(allRooms, id: \.self) { room in
                            Section {
                                let roomPlants = plantStorage.plants.filter {
                                    let plantRoom = ($0.room?.isEmpty == false) ? $0.room! : "Sonstige"
                                    return plantRoom == room
                                }

                                if expandedRooms.contains(room) {
                                    if roomPlants.isEmpty {
                                        HStack {
                                            Image(systemName: "leaf.circle")
                                                .foregroundColor(Color("HTWGreen").opacity(0.3))
                                            Text("Noch keine Pflanzen in diesem Raum")
                                                .font(.system(size: 13))
                                                .foregroundColor(Color("DarkGreen").opacity(0.5))
                                        }
                                        .padding(.vertical, 8)
                                        .listRowBackground(Color.clear)
                                    } else {
                                        ForEach(roomPlants) { plant in
                                            Button {
                                                selectedPlant = plant
                                            } label: {
                                                plantRow(plant: plant)
                                            }
                                            .buttonStyle(.plain)
                                            .listRowBackground(Color.clear)
                                            .listRowInsets(EdgeInsets(top: 6, leading: 0, bottom: 6, trailing: 0))
                                                .swipeActions(edge: .trailing) {
                                                    Button(role: .destructive) {
                                                        plantToDelete = plant
                                                        showDeleteConfirmation = true
                                                    } label: {
                                                        Label("Löschen", systemImage: "trash")
                                                    }
                                                    .tint(.red)
                                                }
                                                .swipeActions(edge: .leading) {
                                                    ForEach(plantStorage.rooms.filter { $0 != room }, id: \.self) { targetRoom in
                                                        Button(targetRoom) {
                                                            movePlantToRoom(plant: plant, newRoom: targetRoom)
                                                        }
                                                        .tint(Color("HTWGreen"))
                                                    }
                                                }
                                        }
                                        .onMove { source, destination in
                                            plantStorage.movePlants(in: room, from: source, to: destination)
                                        }
                                    }
                                }
                            } header: {
                                // Room header with expand/collapse + plant count + menu
                                HStack {
                                    Button {
                                        withAnimation {
                                            if expandedRooms.contains(room) {
                                                expandedRooms.remove(room)
                                            } else {
                                                expandedRooms.insert(room)
                                            }
                                        }
                                    } label: {
                                        HStack(spacing: 8) {
                                            Image(systemName: expandedRooms.contains(room) ? "chevron.down" : "chevron.right")
                                                .font(.system(size: 12, weight: .bold))
                                                .foregroundColor(Color("DarkGreen").opacity(0.5))

                                            Text(room)
                                                .font(.system(size: 16, weight: .bold))
                                                .foregroundColor(Color("DarkGreen"))

                                            let count = plantStorage.plants.filter { ($0.room ?? "Sonstige") == room }.count
                                            Text("(\(count))")
                                                .font(.system(size: 13))
                                                .foregroundColor(Color("DarkGreen").opacity(0.4))
                                        }
                                    }

                                    Spacer()

                                    // Room options menu
                                    Menu {
                                        Button("Raum löschen", systemImage: "trash", role: .destructive) {
                                            roomToDelete = room
                                            deleteRoomButtonEnabled = false
                                            showDeleteRoomConfirmation = true
                                            // Enable delete button after 3 seconds
                                            DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                                                deleteRoomButtonEnabled = true
                                            }
                                        }
                                    } label: {
                                        Image(systemName: "ellipsis")
                                            .font(.system(size: 14, weight: .semibold))
                                            .foregroundColor(Color("DarkGreen").opacity(0.5))
                                            .frame(width: 28, height: 28)
                                    }
                                }
                            }
                        }
                        .onMove { source, destination in
                            plantStorage.moveRooms(from: source, to: destination)
                        }
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                    .environment(\.editMode, .constant(isEditMode ? .active : .inactive))
                    .onAppear {
                        expandedRooms = Set(allRooms)
                    }
                }
            }
        }
        .alert("Neuen Raum hinzufügen", isPresented: $showAddRoom) {
            TextField("Raumname", text: $newRoomName)
            Button("Hinzufügen") {
                if !newRoomName.isEmpty {
                    plantStorage.addRoom(newRoomName)
                    newRoomName = ""
                }
            }
            Button("Abbrechen", role: .cancel) { newRoomName = "" }
        }
        .alert("Pflanze löschen?", isPresented: $showDeleteConfirmation) {
            Button("Abbrechen", role: .cancel) {
                plantToDelete = nil
            }
            Button("Löschen", role: .destructive) {
                if let plant = plantToDelete {
                    plantStorage.removePlant(id: plant.id)
                    plantToDelete = nil
                }
            }
        } message: {
            Text("\"\(plantToDelete?.displayName ?? "")\" wird unwiderruflich aus deiner Sammlung entfernt.")
        }
        .alert("Raum löschen?", isPresented: $showDeleteRoomConfirmation) {
            Button("Abbrechen", role: .cancel) {
                roomToDelete = nil
            }
            Button("Endgültig löschen", role: .destructive) {
                if let room = roomToDelete {
                    // Delete all plants in this room
                    let roomPlants = plantStorage.plants.filter { ($0.room ?? "Sonstige") == room }
                    for plant in roomPlants {
                        plantStorage.removePlant(id: plant.id)
                    }
                    plantStorage.removeRoom(room)
                    roomToDelete = nil
                }
            }
            .disabled(!deleteRoomButtonEnabled)
        } message: {
            let count = plantStorage.plants.filter { ($0.room ?? "Sonstige") == (roomToDelete ?? "") }.count
            if count > 0 {
                Text("⚠️ \(count) Pflanze(n) in \"\(roomToDelete ?? "")\" werden ebenfalls gelöscht! Diese Aktion kann nicht rückgängig gemacht werden.")
            } else {
                Text("Der leere Raum \"\(roomToDelete ?? "")\" wird entfernt.")
            }
        }
        .sheet(item: $selectedPlant) { plant in
            PlantDetailSheet(plant: plant)
        }
        .sheet(isPresented: $showManualAddPlant) {
            ManualAddPlantView()
        }
        .onReceive(NotificationCenter.default.publisher(for: .openManualAddPlant)) { _ in
            showManualAddPlant = true
        }
    }

    // MARK: - Header

    private var headerSection: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text("Meine Sammlung")
                    Image(systemName: "leaf.fill")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(Color("HTWGreen"))
                }
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(Color("DarkGreen"))
                Text("Hier findest du alle deine Pflanzen auf einen Blick.")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(Color("DarkGreen").opacity(0.7))
            }
            Spacer()

            // Edit mode button
            if !plantStorage.plants.isEmpty {
                Button {
                    withAnimation { isEditMode.toggle() }
                } label: {
                    if isEditMode {
                        Text("Fertig")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(Color("HTWGreen"))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(.ultraThinMaterial)
                            .overlay(
                                Capsule()
                                    .fill(Color.white.opacity(0.2))
                            )
                            .clipShape(Capsule())
                    } else {
                        Image(systemName: "arrow.up.arrow.down")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(Color("DarkGreen"))
                            .frame(width: 40, height: 40)
                            .background(.ultraThinMaterial)
                            .clipShape(Circle())
                    }
                }

                // Share button
                Menu {
                    Button {
                        let pdfData = PlantExportService.generateCollectionPDF(
                            plants: plantStorage.plants,
                            rooms: plantStorage.rooms
                        )
                        let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent("Meine_Pflanzensammlung.pdf")
                        try? pdfData.write(to: tempURL)
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                            presentShareSheet(items: [tempURL])
                        }
                    } label: {
                        Label("Als PDF teilen", systemImage: "doc.richtext")
                    }
                    Button {
                        if let jsonData = PlantExportService.exportJSON(plants: plantStorage.plants) {
                            let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent("Meine_Pflanzensammlung.json")
                            try? jsonData.write(to: tempURL)
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                                presentShareSheet(items: [tempURL])
                            }
                        }
                    } label: {
                        Label("Als JSON teilen", systemImage: "curlybraces")
                    }
                } label: {
                    Image(systemName: "square.and.arrow.up")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(Color("DarkGreen"))
                        .frame(width: 40, height: 40)
                        .background(.ultraThinMaterial)
                        .clipShape(Circle())
                }
            }

            // Add menu (plant or room)
            Menu {
                Button {
                    showManualAddPlant = true
                } label: {
                    Label("Pflanze hinzufügen", systemImage: "leaf.fill")
                }
                Button {
                    showAddRoom = true
                } label: {
                    Label("Raum erstellen", systemImage: "plus.rectangle")
                }
            } label: {
                Image(systemName: "plus")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(Color("DarkGreen"))
                    .frame(width: 40, height: 40)
                    .background(.ultraThinMaterial)
                    .clipShape(Circle())
            }
        }
    }

    // MARK: - Empty State

    private var emptyCollectionState: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 24) {
                emptyPlantIllustration
                    .padding(.top, 34)

                VStack(spacing: 10) {
                    Text("Deine Sammlung ist noch leer")
                        .font(.system(size: 21, weight: .bold))
                        .foregroundColor(Color("DarkGreen"))
                        .multilineTextAlignment(.center)

                    Text("Scanne deine erste Pflanze und erstelle deine persönliche Sammlung.")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(Color("DarkGreen").opacity(0.68))
                        .multilineTextAlignment(.center)
                        .lineSpacing(2)
                        .frame(maxWidth: 290)
                }

                Button {
                    NotificationCenter.default.post(name: .switchToTab, object: 2)
                } label: {
                    Label("Erste Pflanze scannen", systemImage: "plus")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(Color("HTWGreen"))
                        .padding(.horizontal, 24)
                        .padding(.vertical, 14)
                        .background {
                            Capsule()
                                .fill(.ultraThinMaterial)
                            Capsule()
                                .fill(Color.white.opacity(0.32))
                        }
                        .clipShape(Capsule())
                        .shadow(color: Color("DarkGreen").opacity(0.12), radius: 12, x: 0, y: 8)
                }
                .buttonStyle(.plain)

                VStack(alignment: .leading, spacing: 14) {
                    Text("So funktioniert’s")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(Color("DarkGreen"))

                    VStack(spacing: 0) {
                        emptyStep(icon: "camera", title: "1. Pflanze scannen", text: "Nutze die Kamera, um deine Pflanze zu erkennen.")
                        Divider().padding(.leading, 78)
                        emptyStep(icon: "leaf", title: "2. Zur Sammlung hinzufügen", text: "Speichere die Pflanze in deiner persönlichen Sammlung.")
                        Divider().padding(.leading, 78)
                        emptyStep(icon: "heart", title: "3. Besser pflegen", text: "Behalte den Überblick und erhalte individuelle Pflegetipps.")
                    }
                    .glassBox(cornerRadius: 14)
                    .shadow(color: Color("DarkGreen").opacity(0.08), radius: 14, x: 0, y: 8)
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
            }
            .frame(maxWidth: .infinity)
            .padding(.bottom, 118)
        }
    }

    private var emptyPlantIllustration: some View {
        ZStack {
            Circle()
                .fill(Color("HTWGreen").opacity(0.14))
                .frame(width: 112, height: 112)
                .offset(y: 18)

            VStack(spacing: -4) {
                Image(systemName: "camera.macro")
                    .font(.system(size: 58, weight: .light))
                    .foregroundColor(Color("DarkGreen").opacity(0.72))

                Image(systemName: "shippingbox.fill")
                    .font(.system(size: 48, weight: .semibold))
                    .foregroundColor(Color("DarkGreen").opacity(0.84))
            }

            ForEach(emptySparkleOffsets, id: \.x) { offset in
                Image(systemName: "sparkle")
                    .font(.system(size: offset.size, weight: .semibold))
                    .foregroundColor(Color("HTWGreen").opacity(0.78))
                    .offset(x: offset.x, y: offset.y)
            }

            Button {
                NotificationCenter.default.post(name: .switchToTab, object: 2)
            } label: {
                Circle()
                    .fill(.ultraThinMaterial)
                    .frame(width: 54, height: 54)
                    .overlay {
                        Image(systemName: "plus")
                            .font(.system(size: 25, weight: .medium))
                            .foregroundColor(Color("HTWGreen"))
                    }
                    .shadow(color: Color("DarkGreen").opacity(0.12), radius: 8, x: 0, y: 4)
            }
            .buttonStyle(.plain)
            .offset(x: 58, y: 54)
        }
        .frame(height: 170)
    }

    private var emptySparkleOffsets: [(x: CGFloat, y: CGFloat, size: CGFloat)] {
        [
            (-70, 20, 10),
            (-52, -16, 8),
            (68, -18, 9),
            (78, 28, 8)
        ]
    }

    private func emptyStep(icon: String, title: String, text: String) -> some View {
        HStack(spacing: 16) {
            Circle()
                .fill(Color("HTWGreen").opacity(0.12))
                .frame(width: 48, height: 48)
                .overlay {
                    Image(systemName: icon)
                        .font(.system(size: 20, weight: .medium))
                        .foregroundColor(Color("HTWGreen"))
                }

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(Color("DarkGreen"))

                Text(text)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(Color("DarkGreen").opacity(0.68))
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 15)
    }

    // MARK: - Plant Row

    private func plantRow(plant: SavedPlantData) -> some View {
        HStack(spacing: 0) {
            // Left: Large image
            if let localImage = plantStorage.loadUserPhoto(for: plant) {
                Image(uiImage: localImage)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 140, height: 200)
                    .clipped()
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            } else if let imageURL = plant.imageURL, let url = URL(string: imageURL) {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .empty:
                        plantImagePlaceholder
                            .overlay(ProgressView().tint(Color("HTWGreen")))
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                            .frame(width: 140, height: 200)
                            .clipped()
                    case .failure:
                        plantImagePlaceholder
                    @unknown default:
                        plantImagePlaceholder
                    }
                }
                .frame(width: 140, height: 200)
                .clipShape(RoundedRectangle(cornerRadius: 12))
            } else {
                plantImagePlaceholder
            }

            // Right: Name + 3 action rows
            VStack(alignment: .leading, spacing: 10) {
                // Name + Menu
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(plant.displayName)
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(Color("DarkGreen"))
                            .lineLimit(2)

                        HStack(spacing: 4) {
                            Image(systemName: "heart.fill")
                                .font(.system(size: 11))
                                .foregroundColor(Color("HTWGreen"))
                            Text("Gesundheit: Gut")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(Color("DarkGreen").opacity(0.7))
                        }
                    }

                    Spacer()

                    Menu {
                        Menu("Verschieben nach") {
                            ForEach(plantStorage.rooms.filter { $0 != (plant.room ?? "") }, id: \.self) { targetRoom in
                                Button(targetRoom) {
                                    movePlantToRoom(plant: plant, newRoom: targetRoom)
                                }
                            }
                        }
                        Divider()
                        Button("Löschen", systemImage: "trash", role: .destructive) {
                            plantToDelete = plant
                            showDeleteConfirmation = true
                        }
                    } label: {
                        Image(systemName: "ellipsis")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(Color("DarkGreen"))
                            .frame(width: 32, height: 32)
                            .background(Color("DarkGreen").opacity(0.08))
                            .clipShape(Circle())
                    }
                }

                Divider()

                // 1. Gießen
                HStack(spacing: 8) {
                    Image(systemName: "drop.fill")
                        .font(.system(size: 16))
                        .foregroundColor(plant.isWateringDue ? .red : .blue)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Nächstes Gießen")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(Color("DarkGreen").opacity(0.5))
                        Text(plant.wateringStatusLabel)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(plant.isWateringDue ? .red : Color("DarkGreen"))
                    }
                    Spacer()
                    Button {
                        plantStorage.waterPlant(id: plant.id)
                    } label: {
                        Text("Gießen")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(Color("HTWGreen"))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(Color("HTWGreen").opacity(0.15))
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.borderless)
                }

                // 2. Abstauben
                HStack(spacing: 8) {
                    Image(systemName: "sparkles")
                        .font(.system(size: 16))
                        .foregroundColor(.orange)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Zuletzt abgestaubt")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(Color("DarkGreen").opacity(0.5))
                        Text(plant.lastDusted != nil ? formattedShortDate(plant.lastDusted!) : "Noch nie")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(Color("DarkGreen"))
                    }
                    Spacer()
                    Button {
                        plantStorage.dustPlant(id: plant.id)
                    } label: {
                        Text("Abstauben")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(Color("HTWGreen"))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(Color("HTWGreen").opacity(0.15))
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.borderless)
                }

                // 3. Düngen
                HStack(spacing: 8) {
                    Image(systemName: "leaf.fill")
                        .font(.system(size: 16))
                        .foregroundColor(Color("HTWGreen"))
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Zuletzt gedüngt")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(Color("DarkGreen").opacity(0.5))
                        Text(plant.lastFertilized != nil ? formattedShortDate(plant.lastFertilized!) : "Noch nie")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(Color("DarkGreen"))
                    }
                    Spacer()
                    Button {
                        plantStorage.fertilizePlant(id: plant.id)
                    } label: {
                        Text("Düngen")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(Color("HTWGreen"))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(Color("HTWGreen").opacity(0.15))
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.borderless)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 12)
        }
        .glassBox(cornerRadius: 14)
    }

    private var plantImagePlaceholder: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color.white.opacity(0.32),
                    Color("HTWGreen").opacity(0.16)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            Circle()
                .fill(Color("HTWGreen").opacity(0.12))
                .frame(width: 70, height: 70)

            Image(systemName: "leaf.fill")
                .font(.system(size: 36, weight: .semibold))
                .foregroundColor(Color("HTWGreen").opacity(0.72))
        }
        .frame(width: 140, height: 200)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - Data Operations

    private func movePlantToRoom(plant: SavedPlantData, newRoom: String) {
        var updatedPlant = plant
        updatedPlant.room = newRoom
        plantStorage.updatePlant(updatedPlant)
    }

    private func formattedShortDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd.MM."
        return formatter.string(from: date)
    }
}

#Preview {
    PlanView()
        .environmentObject(PlantStorageService())
}
