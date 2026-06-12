//
//  PlanView.swift
//  PlantCare
//
//  Created by Omid Mohammad on 11.05.26.
//

import SwiftData
import SwiftUI

// Collection screen: Shows saved plants grouped by room
struct PlanView: View {
    var onScanRequested: () -> Void = { }
    @Query(sort: \CollectionPlantItem.addedAt, order: .reverse) private var collectionItems: [CollectionPlantItem]

    // Placeholder plant data (will be replaced with persistence later)
    @State private var plants: [SavedPlant] = [
        SavedPlant(name: "Monstera", nickname: "Monsti", room: "Wohnzimmer", nextWatering: "Heute", nextFertilizing: "In 5 Tagen", imageURL: nil),
        SavedPlant(name: "Aloe Vera", nickname: nil, room: "Wohnzimmer", nextWatering: "Morgen", nextFertilizing: "In 2 Wochen", imageURL: nil),
        SavedPlant(name: "Ficus", nickname: "Fifi", room: "Schlafzimmer", nextWatering: "In 3 Tagen", nextFertilizing: "In 1 Woche", imageURL: nil),
        SavedPlant(name: "Basilikum", nickname: nil, room: "Küche", nextWatering: "Heute", nextFertilizing: "In 3 Tagen", imageURL: nil)
    ]

    private var displayedPlants: [SavedPlant] {
        plants + collectionItems.map { item in
            SavedPlant(
                name: item.plantName,
                nickname: nil,
                room: item.room,
                nextWatering: item.nextWatering,
                nextFertilizing: item.nextFertilizing,
                imageURL: item.imageURL
            )
        }
    }

    // Placeholder counts
    private var dueTodayCount: Int {
        displayedPlants.filter { $0.nextWatering == "Heute" }.count
    }
    private var dueThisWeekCount: Int {
        displayedPlants.count
    }

    // Group plants by room
    private var plantsByRoom: [String: [SavedPlant]] {
        Dictionary(grouping: displayedPlants, by: { $0.room ?? "Sonstige" })
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 22) {
                // Header inside oval area
                headerSection

                if displayedPlants.isEmpty {
                    emptyCollectionState
                } else {
                    // Watering reminder boxes
                    wateringReminders

                    // Plants grouped by room
                    ForEach(plantsByRoom.keys.sorted(), id: \.self) { room in
                        roomSection(room: room, plants: plantsByRoom[room] ?? [])
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)
            .padding(.bottom, 120)
        }
        .background(BackgroundView())
    }

    // MARK: - Header

    private var headerSection: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Meine Pflanzen")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.white)
                Text("Hier sind alle deine Pflanzen auf einen Blick.")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white.opacity(0.7))
            }
            Spacer()
            // Add button with dropdown menu
            Menu {
                Button {
                    // TODO: Manual add flow
                } label: {
                    Label("Pflanze manuell hinzufügen", systemImage: "plus.circle")
                }
                Button {
                    onScanRequested()
                } label: {
                    Label("Pflanze scannen", systemImage: "camera")
                }
            } label: {
                Image(systemName: "plus")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(Color("DarkGreen"))
                    .frame(width: 36, height: 36)
                    .background(Color.white)
                    .clipShape(Circle())
            }
        }
    }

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

    // MARK: - Plant Row

    private func plantRow(plant: SavedPlant) -> some View {
        HStack(spacing: 12) {
            // Plant image placeholder
            RoundedRectangle(cornerRadius: 10)
                .fill(Color("HTWGreen").opacity(0.1))
                .frame(width: 60, height: 60)
                .overlay(
                    Image(systemName: "leaf.fill")
                        .font(.system(size: 22))
                        .foregroundColor(Color("HTWGreen").opacity(0.4))
                )

            // Plant info
            VStack(alignment: .leading, spacing: 4) {
                Text(plant.displayName)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(Color("DarkGreen"))

                HStack(spacing: 12) {
                    Label(plant.nextWatering, systemImage: "drop")
                        .font(.system(size: 11))
                        .foregroundColor(Color("HTWBlue"))
                    Label(plant.nextFertilizing, systemImage: "leaf")
                        .font(.system(size: 11))
                        .foregroundColor(Color("HTWGreen"))
                }
            }

            Spacer()

            // Action buttons
            VStack(spacing: 6) {
                HStack(spacing: 8) {
                    // Water button
                    Button {
                        // TODO: Mark as watered
                    } label: {
                        Image(systemName: "drop.fill")
                            .font(.system(size: 12))
                            .foregroundColor(.white)
                            .frame(width: 28, height: 28)
                            .background(Color("HTWBlue"))
                            .clipShape(Circle())
                    }
                    // Dust button
                    Button {
                        // TODO: Mark as dusted
                    } label: {
                        Image(systemName: "sparkles")
                            .font(.system(size: 12))
                            .foregroundColor(.white)
                            .frame(width: 28, height: 28)
                            .background(Color("HTWOrange"))
                            .clipShape(Circle())
                    }
                    // More options
                    Button {
                        // TODO: Show options menu
                    } label: {
                        Image(systemName: "ellipsis")
                            .font(.system(size: 12))
                            .foregroundColor(Color("DarkGreen"))
                            .frame(width: 28, height: 28)
                            .background(Color("DarkGreen").opacity(0.1))
                            .clipShape(Circle())
                    }
                }
            }
        }
        .padding(14)
        .background(Color.white.opacity(0.85))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

// Placeholder model for saved plants
struct SavedPlant: Identifiable {
    let id = UUID()
    let name: String
    let nickname: String?
    let room: String?
    let nextWatering: String
    let nextFertilizing: String
    let imageURL: String?

    var displayName: String {
        nickname ?? name
    }
}

#Preview {
    PlanView()
}
