//
//  HomeView.swift
//  PlantCare
//
//  Created by Omid Mohammad on 11.05.26.
//

import SwiftUI
import TipKit

// Home screen: Overview and quick actions
struct HomeView: View {
    @EnvironmentObject var plantStorage: PlantStorageService
    private let homeTip = HomeTip()

    // Dynamic care tasks from saved plants
    private var duePlants: [SavedPlantData] {
        plantStorage.plants.filter { $0.isWateringDue }
    }

    private var totalPlants: Int {
        plantStorage.plants.count
    }

    // Weather state
    @State private var weather: WeatherData?
    @State private var weatherErrorMessage: String?
    @State private var isLoadingWeather: Bool = true
    @State private var showUpcomingReminders: Bool = false
    @StateObject private var locationManager = HomeLocationManager()
    private let weatherService = WeatherService()

    // Greeting based on time of day
    // Plants due soon (next 3 days, but not overdue/today)
    private var upcomingPlants: [SavedPlantData] {
        plantStorage.plants.filter {
            guard let days = $0.daysUntilWatering else { return false }
            return days > 0 && days <= 3
        }
    }

    private var greetingText: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12: return "Guten Morgen"
        case 12..<17: return "Guten Tag"
        case 17..<21: return "Guten Abend"
        default: return "Gute Nacht"
        }
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 24) {
                topBar
                weatherCard
                heroCard
                quickActions
                todaySection
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)
            .padding(.bottom, 100)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(BackgroundView())
        .task {
            await loadWeather()
        }
        .onDisappear {
            HomeTip.hasBeenSeen = true
        }
    }

    private var topBar: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Pflanzbar")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(Color("DarkGreen").opacity(0.78))
                Text(greetingText)
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(Color("DarkGreen"))
            }
            Spacer()
            Button {
                showUpcomingReminders = true
            } label: {
                Image(systemName: "bell.fill")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(Color("DarkGreen"))
                    .frame(width: 40, height: 40)
                    .background(.ultraThinMaterial)
                    .clipShape(Circle())
            }
            .accessibilityLabel("Benachrichtigungen")
            .sheet(isPresented: $showUpcomingReminders) {
                upcomingRemindersSheet
            }
        }
    }

    private var heroCard: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(alignment: .top, spacing: 16) {
                VStack(alignment: .leading, spacing: 8) {
                    if duePlants.isEmpty && totalPlants > 0 {
                        Text("Alles erledigt! Dein Dschungel ist versorgt. 🌿")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(Color("DarkGreen"))
                            .fixedSize(horizontal: false, vertical: true)
                    } else if totalPlants == 0 {
                        Text("Scanne deine erste Pflanze und starte deine Sammlung!")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(Color("DarkGreen"))
                            .fixedSize(horizontal: false, vertical: true)
                    } else {
                        Text("Heute \(duePlants.count == 1 ? "braucht 1 Pflanze" : "brauchen \(duePlants.count) Pflanzen") deine Pflege.")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(Color("DarkGreen"))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Text("Starte mit den wichtigsten Aufgaben und halte deinen kleinen Dschungel gesund.")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(Color("DarkGreen").opacity(0.66))
                        .lineSpacing(2)
                }
                Spacer(minLength: 10)
                ZStack {
                    Circle()
                        .fill(Color("HTWGreen").opacity(0.16))
                    Image(systemName: "leaf.fill")
                        .font(.system(size: 38, weight: .bold))
                        .foregroundColor(Color("HTWGreen"))
                }
                .frame(width: 74, height: 74)
            }
            HStack(spacing: 10) {
                HomeMetric(value: "\(duePlants.count)", label: "fällig")
                HomeMetric(value: "\(totalPlants)", label: "Pflanzen")
                HomeMetric(value: totalPlants > 0 ? "\(Int((1.0 - Double(duePlants.count) / Double(totalPlants)) * 100))%" : "–", label: "gesund")
            }
        }
        .padding(20)
        .glassBox(cornerRadius: 14)
        .popoverTip(homeTip)
        .padding(.top, 8)
    }

    private var quickActions: some View {
        HStack(spacing: 12) {
            // Scan button
            Button {
                NotificationCenter.default.post(name: .switchToTab, object: 2)
            } label: {
                VStack(alignment: .leading, spacing: 10) {
                    Image(systemName: "camera.fill")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(Color("HTWGreen"))
                        .frame(width: 38, height: 38)
                        .background(Color("HTWGreen").opacity(0.16))
                        .clipShape(Circle())
                    VStack(alignment: .leading, spacing: 3) {
                        Text("Scan")
                            .font(.system(size: 17, weight: .bold))
                            .foregroundColor(Color("DarkGreen"))
                        Text("Pflanze erkennen")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(Color("DarkGreen").opacity(0.5))
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(16)
                .glassBox(cornerRadius: 14)
            }

            // Add plant button
            Button {
                NotificationCenter.default.post(name: .switchToTab, object: 3)
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    NotificationCenter.default.post(name: .openManualAddPlant, object: nil)
                }
            } label: {
                VStack(alignment: .leading, spacing: 10) {
                    Image(systemName: "plus")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(Color("HTWOrange"))
                        .frame(width: 38, height: 38)
                        .background(Color("HTWOrange").opacity(0.16))
                        .clipShape(Circle())
                    VStack(alignment: .leading, spacing: 3) {
                        Text("Neu")
                            .font(.system(size: 17, weight: .bold))
                            .foregroundColor(Color("DarkGreen"))
                        Text("Pflanze hinzufügen")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(Color("DarkGreen").opacity(0.5))
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(16)
                .glassBox(cornerRadius: 14)
            }
        }
    }

    // Weather card showing current conditions
    private var weatherCard: some View {
        HStack(spacing: 14) {
            if let weather = weather {
                Image(systemName: weather.icon)
                    .font(.system(size: 28))
                    .foregroundColor(Color("HTWOrange"))

                VStack(alignment: .leading, spacing: 2) {
                    Text("\(Int(weather.temperature))°C")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(Color("DarkGreen"))
                    Text("\(weather.condition) · \(locationManager.cityName ?? "")")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(Color("DarkGreen").opacity(0.6))
                }

                Spacer()

                // Weather warnings for outdoor plants
                if weather.isThunderstorm {
                    Text("⚡ Gewitter – Pflanzen reinholen!")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(.red)
                } else if weather.isRaining {
                    Text("🌧 Outdoor-Pflanzen nicht gießen")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(Color("HTWBlue"))
                }
            } else if let weatherErrorMessage {
                Image(systemName: "wifi.exclamationmark")
                    .font(.system(size: 26, weight: .semibold))
                    .foregroundColor(Color("HTWOrange"))

                VStack(alignment: .leading, spacing: 3) {
                    Text("Wetter nicht verfügbar")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(Color("DarkGreen"))
                    Text(weatherErrorMessage)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(Color("DarkGreen").opacity(0.64))
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer(minLength: 0)
            } else if isLoadingWeather {
                ProgressView()
                    .frame(maxWidth: .infinity)
            }
        }
        .padding(16)
        .glassBox(cornerRadius: 14)
    }

    // Fetch weather using current location
    private func loadWeather() async {
        isLoadingWeather = true
        weatherErrorMessage = nil

        // Wait briefly for location
        try? await Task.sleep(nanoseconds: 2_000_000_000)

        let lat = locationManager.latitude ?? 52.457 // Default: Berlin
        let lon = locationManager.longitude ?? 13.526

        do {
            weather = try await weatherService.fetchWeather(latitude: lat, longitude: lon)
        } catch {
            print("[Weather] Error: \(error)")
            weather = nil
            weatherErrorMessage = "Prüfe deine Internetverbindung und versuche es später erneut."
        }

        isLoadingWeather = false
    }

    private var todaySection: some View {
        VStack(alignment: .leading, spacing: 14) {
            // "Heute fällig" header
            HStack {
                Text("Heute fällig")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(Color("DarkGreen"))
                Spacer()
                Button("Sammlung öffnen") {
                    NotificationCenter.default.post(name: .switchToTab, object: 3)
                }
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(Color("HTWGreen"))
            }

            if duePlants.isEmpty {
                HStack(spacing: 12) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 24))
                        .foregroundColor(Color("HTWGreen"))
                    Text("Keine Aufgaben fällig – gut gemacht!")
                        .font(.system(size: 15))
                        .foregroundColor(Color("DarkGreen").opacity(0.6))
                }
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .glassBox(cornerRadius: 14)
            } else {
                VStack(spacing: 10) {
                    ForEach(duePlants) { plant in
                        plantTaskRow(plant: plant, urgent: true)
                    }
                }
            }

            // "Demnächst" section
            if !upcomingPlants.isEmpty {
                Text("Demnächst")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(Color("DarkGreen"))
                    .padding(.top, 8)

                VStack(spacing: 10) {
                    ForEach(upcomingPlants) { plant in
                        plantTaskRow(plant: plant, urgent: false)
                    }
                }
            }
        }
    }

    private func plantTaskRow(plant: SavedPlantData, urgent: Bool) -> some View {
        HStack(spacing: 14) {
            // Plant image
            if let imageURL = plant.imageURL, let url = URL(string: imageURL) {
                AsyncImage(url: url) { image in
                    image
                        .resizable()
                        .scaledToFill()
                        .frame(width: 42, height: 42)
                        .clipShape(Circle())
                } placeholder: {
                    Circle()
                        .fill(Color("HTWGreen").opacity(0.1))
                        .frame(width: 42, height: 42)
                }
            } else {
                Image(systemName: "leaf.fill")
                    .font(.system(size: 17))
                    .foregroundColor(Color("HTWGreen"))
                    .frame(width: 42, height: 42)
                    .background(Color("HTWGreen").opacity(0.16))
                    .clipShape(Circle())
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(plant.displayName)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(Color("DarkGreen"))
                Text(plant.wateringStatusLabel)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(urgent ? .red : Color("HTWGreen"))
            }

            Spacer()

            Button {
                plantStorage.waterPlant(id: plant.id)
            } label: {
                Text("Gießen")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(urgent ? Color("Sand") : Color("HTWGreen"))
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(urgent ? Color("HTWGreen") : Color("HTWGreen").opacity(0.2))
                    .clipShape(Capsule())
            }
        }
        .padding(14)
        .glassBox(cornerRadius: 14)
    }

    // MARK: - Upcoming Reminders Sheet

    private var upcomingRemindersSheet: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    let upcoming = plantStorage.plants
                        .filter { $0.nextWateringDate != nil }
                        .sorted { ($0.daysUntilWatering ?? 999) < ($1.daysUntilWatering ?? 999) }

                    if upcoming.isEmpty {
                        VStack(spacing: 12) {
                            Image(systemName: "bell.slash")
                                .font(.system(size: 40))
                                .foregroundColor(Color("DarkGreen").opacity(0.3))
                            Text("Keine anstehenden Erinnerungen")
                                .font(.system(size: 15, weight: .medium))
                                .foregroundColor(Color("DarkGreen").opacity(0.6))
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.top, 60)
                    } else {
                        ForEach(upcoming) { plant in
                            HStack(spacing: 12) {
                                Image(systemName: "drop.fill")
                                    .font(.system(size: 16))
                                    .foregroundColor(plant.isWateringDue ? .red : .blue)

                                VStack(alignment: .leading, spacing: 2) {
                                    Text(plant.displayName)
                                        .font(.system(size: 15, weight: .semibold))
                                        .foregroundColor(Color("DarkGreen"))
                                    Text(plant.wateringStatusLabel)
                                        .font(.system(size: 13))
                                        .foregroundColor(plant.isWateringDue ? .red : Color("DarkGreen").opacity(0.6))
                                }

                                Spacer()

                                if let room = plant.room, !room.isEmpty {
                                    Text(room)
                                        .font(.system(size: 12))
                                        .foregroundColor(Color("DarkGreen").opacity(0.4))
                                }
                            }
                            .padding(12)
                            .glassBox(cornerRadius: 10)
                        }
                    }
                }
                .padding(20)
            }
            .background(Color("Sand").ignoresSafeArea())
            .navigationTitle("Gieß-Erinnerungen")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Fertig") {
                        showUpcomingReminders = false
                    }
                    .foregroundColor(Color("HTWGreen"))
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}

private struct HomeMetric: View {
    let value: String
    let label: String

    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(Color("DarkGreen"))
            Text(label)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(Color("DarkGreen").opacity(0.58))
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(Color("Sand").opacity(0.64))
    }
}

#Preview {
    HomeView()
        .environmentObject(PlantStorageService())
}
