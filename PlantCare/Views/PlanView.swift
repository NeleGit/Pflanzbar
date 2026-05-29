//
//  PlanView.swift
//  PlantCare
//
//  Created by Omid Mohammad on 11.05.26.
//

import SwiftUI

// Collection screen: Shows saved plants grouped by room
struct PlanView: View {
    // Placeholder plant data (will be replaced with persistence later)
    @State private var plants: [SavedPlant] = [
        SavedPlant(name: "Monstera", nickname: "Monsti", room: "Wohnzimmer", nextWatering: "Heute", nextFertilizing: "In 5 Tagen", imageURL: nil),
        SavedPlant(name: "Aloe Vera", nickname: nil, room: "Wohnzimmer", nextWatering: "Morgen", nextFertilizing: "In 2 Wochen", imageURL: nil),
        SavedPlant(name: "Ficus", nickname: "Fifi", room: "Schlafzimmer", nextWatering: "In 3 Tagen", nextFertilizing: "In 1 Woche", imageURL: nil),
        SavedPlant(name: "Basilikum", nickname: nil, room: "Küche", nextWatering: "Heute", nextFertilizing: "In 3 Tagen", imageURL: nil)
    ]

    // Placeholder counts
    private var dueTodayCount: Int {
        plants.filter { $0.nextWatering == "Heute" }.count
    }
    private var dueThisWeekCount: Int {
        plants.count
    }

    // Group plants by room
    private var plantsByRoom: [String: [SavedPlant]] {
        Dictionary(grouping: plants, by: { $0.room ?? "Sonstige" })
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 22) {
                // Header inside oval area
                headerSection

                // Watering reminder boxes
                wateringReminders

                // Plants grouped by room
                ForEach(plantsByRoom.keys.sorted(), id: \.self) { room in
                    roomSection(room: room, plants: plantsByRoom[room] ?? [])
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
                    // TODO: Navigate to scan tab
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
