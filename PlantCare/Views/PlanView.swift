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
<<<<<<< HEAD
    @EnvironmentObject var plantStorage: PlantStorageService
    private let collectionTip = CollectionTip()
=======

    // Placeholder plant data (will be replaced with persistence later)
    @State private var plants: [SavedPlant] = [
        SavedPlant(name: "Monstera", nickname: "Monsti", room: "Wohnzimmer", nextWatering: "Heute", nextFertilizing: "In 5 Tagen", imageURL: nil),
        SavedPlant(name: "Aloe Vera", nickname: nil, room: "Wohnzimmer", nextWatering: "Morgen", nextFertilizing: "In 2 Wochen", imageURL: nil),
        SavedPlant(name: "Ficus", nickname: "Fifi", room: "Schlafzimmer", nextWatering: "In 3 Tagen", nextFertilizing: "In 1 Woche", imageURL: nil),
        SavedPlant(name: "Basilikum", nickname: nil, room: "Küche", nextWatering: "Heute", nextFertilizing: "In 3 Tagen", imageURL: nil)
    ]
>>>>>>> 7b3ff7d (added view for empty collection)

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

<<<<<<< HEAD
                if plantStorage.plants.isEmpty {
                    // Empty state inside the normal layout
                    VStack(spacing: 16) {
                        Spacer()
                        Image(systemName: "leaf.circle")
                            .font(.system(size: 60))
                            .foregroundColor(Color("HTWGreen").opacity(0.4))
                        Text("Noch kein Dschungel hier?")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(Color("DarkGreen"))
                        Text("Scanne deine erste Pflanze!")
                            .font(.system(size: 15))
                            .foregroundColor(Color("DarkGreen").opacity(0.6))

                        // Action buttons
                        VStack(spacing: 10) {
                            Button {
                                // Navigate to Scan tab
                                NotificationCenter.default.post(name: .switchToTab, object: 2)
                            } label: {
                                Label("Pflanze scannen", systemImage: "camera.fill")
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 12)
                                    .background(Color("HTWGreen"))
                                    .clipShape(RoundedRectangle(cornerRadius: 10))
                            }

                            Button {
                                // Navigate to Scan tab and open manual search
                                NotificationCenter.default.post(name: .switchToTab, object: 2)
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                                    NotificationCenter.default.post(name: .openManualSearch, object: nil)
                                }
                            } label: {
                                Label("Manuell suchen", systemImage: "magnifyingglass")
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundColor(Color("DarkGreen"))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 12)
                                    .background(Color("DarkGreen").opacity(0.08))
                                    .clipShape(RoundedRectangle(cornerRadius: 10))
                            }
                        }
                        .padding(.horizontal, 40)
                        .padding(.top, 8)

                        Spacer()
                    }
                    .frame(maxWidth: .infinity)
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
=======
                if plants.isEmpty {
                    emptyCollectionState
                } else {
                    // Watering reminder boxes
                    wateringReminders

                    // Plants grouped by room
                    ForEach(plantsByRoom.keys.sorted(), id: \.self) { room in
                        roomSection(room: room, plants: plantsByRoom[room] ?? [])
>>>>>>> 7b3ff7d (added view for empty collection)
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
                Text("Meine Pflanzen")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(Color("DarkGreen"))
                Text("Hier sind alle deine Pflanzen auf einen Blick.")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(Color("DarkGreen").opacity(0.7))
            }
            Spacer()

            // Edit mode button
            Button {
                withAnimation { isEditMode.toggle() }
            } label: {
                Image(systemName: isEditMode ? "checkmark" : "arrow.up.arrow.down")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(Color("DarkGreen"))
                    .frame(width: 40, height: 40)
                    .background(.ultraThinMaterial)
                    .clipShape(Circle())
            }

            // Add menu (plant or room)
            Menu {
                Button {
                    showManualAddPlant = true
                } label: {
                    Label("Pflanze hinzufügen", systemImage: "leaf.fill")
                }
                Button {
<<<<<<< HEAD
                    showAddRoom = true
=======
                    onScanRequested()
>>>>>>> 7b3ff7d (added view for empty collection)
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

<<<<<<< HEAD
=======
    // MARK: - Empty State

    private var emptyCollectionState: some View {
        VStack(spacing: 28) {
            Spacer(minLength: 18)

            VStack(spacing: 20) {
                emptyPlantIllustration

                VStack(spacing: 10) {
                    Text("Deine Sammlung ist noch leer")
                        .font(.system(size: 21, weight: .bold))
                        .foregroundColor(Color("DarkGreen"))
                        .multilineTextAlignment(.center)

                    Text("Scanne deine erste Pflanze und erstelle deine persönliche Sammlung.")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(Color("DarkGreen").opacity(0.72))
                        .multilineTextAlignment(.center)
                        .lineSpacing(2)
                        .frame(maxWidth: 290)
                }

                Button {
                    onScanRequested()
                } label: {
                    Label("Erste Pflanze scannen", systemImage: "plus")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(Color("HTWGreen"))
                        .padding(.horizontal, 24)
                        .padding(.vertical, 15)
                        .background(Color.white.opacity(0.72))
                        .clipShape(Capsule())
                        .shadow(color: Color("DarkGreen").opacity(0.14), radius: 12, x: 0, y: 8)
                }
                .buttonStyle(.plain)
            }
            .frame(maxWidth: .infinity)
            .padding(.top, 12)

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
                .background(Color.white.opacity(0.62))
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .shadow(color: Color("DarkGreen").opacity(0.08), radius: 14, x: 0, y: 8)
            }
        }
    }

    private var emptyPlantIllustration: some View {
        ZStack {
            Circle()
                .fill(Color("HTWGreen").opacity(0.14))
                .frame(width: 112, height: 112)
                .offset(y: 12)

            VStack(spacing: 0) {
                Image(systemName: "camera.macro")
                    .font(.system(size: 60, weight: .light))
                    .foregroundColor(Color("DarkGreen").opacity(0.72))
                    .padding(.bottom, -2)

                RoundedRectangle(cornerRadius: 8)
                    .fill(Color("DarkGreen"))
                    .frame(width: 74, height: 48)
                    .overlay(alignment: .top) {
                        RoundedRectangle(cornerRadius: 3)
                            .fill(Color("DarkGreen").opacity(0.92))
                            .frame(width: 86, height: 15)
                            .offset(y: -6)
                    }
            }

            Button {
                onScanRequested()
            } label: {
                Circle()
                    .fill(Color.white.opacity(0.8))
                    .frame(width: 58, height: 58)
                    .overlay {
                        Image(systemName: "plus")
                            .font(.system(size: 26, weight: .medium))
                            .foregroundColor(Color("HTWGreen"))
                    }
                    .shadow(color: Color("DarkGreen").opacity(0.12), radius: 8, x: 0, y: 4)
            }
            .buttonStyle(.plain)
            .offset(x: 58, y: 46)
        }
        .frame(height: 160)
    }

    private func emptyStep(icon: String, title: String, text: String) -> some View {
        HStack(spacing: 16) {
            Circle()
                .fill(Color("HTWGreen").opacity(0.12))
                .frame(width: 48, height: 48)
                .overlay {
                    Image(systemName: icon)
                        .font(.system(size: 21, weight: .medium))
                        .foregroundColor(Color("HTWGreen"))
                }

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(Color("DarkGreen"))

                Text(text)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(Color("DarkGreen").opacity(0.72))
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 16)
    }

    // MARK: - Watering Reminders

    private var wateringReminders: some View {
        HStack(spacing: 12) {
            // Today due
            reminderBox(
                icon: "drop.fill",
                title: "Heute fällig",
                count: dueTodayCount,
                color: Color("HTWBlue")
            )
            // This week
            reminderBox(
                icon: "calendar",
                title: "Diese Woche",
                count: dueThisWeekCount,
                color: Color("HTWGreen")
            )
        }
    }

    private func reminderBox(icon: String, title: String, count: Int, color: Color) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(color)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(Color("DarkGreen").opacity(0.6))
                Text("\(count)")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(Color("DarkGreen"))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(Color.white.opacity(0.85))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - Room Section

    private func roomSection(room: String, plants: [SavedPlant]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(room)
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(Color("DarkGreen"))

            ForEach(plants) { plant in
                plantRow(plant: plant)
            }
        }
    }

>>>>>>> 7b3ff7d (added view for empty collection)
    // MARK: - Plant Row

    private func plantRow(plant: SavedPlantData) -> some View {
        HStack(spacing: 0) {
            // Left: Large plant image (local photo > API image > placeholder)
            if let localImage = plantStorage.loadUserPhoto(for: plant) {
                Image(uiImage: localImage)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 130, height: 170)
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
                            .frame(width: 130, height: 170)
                            .clipped()
                    case .failure:
                        plantImagePlaceholder
                    @unknown default:
                        plantImagePlaceholder
                    }
                }
                .frame(width: 130, height: 170)
                .clipShape(RoundedRectangle(cornerRadius: 12))
            } else {
                plantImagePlaceholder
            }

            // Right: Info section
            VStack(alignment: .leading, spacing: 8) {
                // Name + Three-dot menu
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(plant.displayName)
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(Color("DarkGreen"))

                        // Health status
                        HStack(spacing: 4) {
                            Image(systemName: "heart.fill")
                                .font(.system(size: 11))
                                .foregroundColor(Color("HTWGreen"))
                            Text("Gesundheitsstatus: Gut")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(Color("DarkGreen").opacity(0.7))
                        }
                    }

                    Spacer()

                    // Three-dot menu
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
                            .frame(width: 34, height: 34)
                            .background(Color("DarkGreen").opacity(0.08))
                            .clipShape(Circle())
                    }
                }

                // Watering & Fertilizing schedule
                HStack(spacing: 14) {
                    HStack(spacing: 6) {
                        Image(systemName: "drop")
                            .font(.system(size: 14))
                            .foregroundColor(plant.isWateringDue ? .red : Color("HTWGreen"))
                        VStack(alignment: .leading, spacing: 1) {
                            Text("Nächstes Gießen")
                                .font(.system(size: 10, weight: .medium))
                                .foregroundColor(Color("DarkGreen").opacity(0.5))
                            Text(plant.wateringStatusLabel)
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(plant.isWateringDue ? .red : Color("DarkGreen"))
                            if let nextDate = plant.nextWateringDate {
                                Text("(\(formattedShortDate(nextDate)))")
                                    .font(.system(size: 10))
                                    .foregroundColor(Color("DarkGreen").opacity(0.4))
                            }
                        }
                    }

                    Rectangle()
                        .fill(Color("DarkGreen").opacity(0.1))
                        .frame(width: 1, height: 36)

                    HStack(spacing: 6) {
                        Image(systemName: "leaf")
                            .font(.system(size: 14))
                            .foregroundColor(Color("DarkGreen").opacity(0.6))
                        VStack(alignment: .leading, spacing: 1) {
                            Text("Nächstes Düngen")
                                .font(.system(size: 10, weight: .medium))
                                .foregroundColor(Color("DarkGreen").opacity(0.5))
                            Text("–")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(Color("DarkGreen"))
                        }
                    }
                }

                // Action buttons
                HStack(spacing: 8) {
                    Button {
                        plantStorage.waterPlant(id: plant.id)
                    } label: {
                        Label("Gießen", systemImage: "drop.fill")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(Color("HTWGreen"))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(Color("HTWGreen").opacity(0.2))
                            .clipShape(Capsule())
                    }

                    Button {
                        plantStorage.dustPlant(id: plant.id)
                    } label: {
                        Label("Abstauben", systemImage: "sparkles")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(Color("HTWGreen"))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(Color("HTWGreen").opacity(0.1))
                            .clipShape(Capsule())
                    }
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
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
                .frame(width: 86, height: 86)

            Image(systemName: "leaf.fill")
                .font(.system(size: 46, weight: .semibold))
                .foregroundColor(Color("HTWGreen").opacity(0.72))
        }
        .frame(width: 130, height: 170)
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
