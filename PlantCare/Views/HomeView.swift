//
//  HomeView.swift
//  PlantCare
//
//  Created by Omid Mohammad on 11.05.26.
//

import SwiftUI

// Home screen: Overview and quick actions
struct HomeView: View {
    private let careTasks = [
        HomeCareTask(icon: "drop.fill", title: "Monstera gießen", subtitle: "Wohnzimmer", color: Color("HTWBlue")),
        HomeCareTask(icon: "sun.max.fill", title: "Ficus ans Fenster", subtitle: "Schlafzimmer", color: Color("HTWOrange")),
        HomeCareTask(icon: "leaf.fill", title: "Aloe prüfen", subtitle: "Küche", color: Color("HTWGreen"))
    ]

    // Weather state
    @State private var weather: WeatherData?
    @State private var weatherErrorMessage: String?
    @State private var isLoadingWeather: Bool = true
    @StateObject private var locationManager = HomeLocationManager()
    private let weatherService = WeatherService()

    // Greeting based on time of day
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
            VStack(alignment: .leading, spacing: 22) {
                topBar
                weatherCard
                heroCard
                quickActions
                todaySection
            }
            .padding(.horizontal, 24)
            .padding(.top, 20)
            .padding(.bottom, 120)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(BackgroundView())
        .task {
            await loadWeather()
        }
    }

    private var topBar: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 4) {
                Text("PlantCare")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.white.opacity(0.78))
                Text(greetingText)
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(.white)
            }
            Spacer()
            Button {
                // TODO: Open notifications.
            } label: {
                Image(systemName: "bell.fill")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(Color("DarkGreen"))
                    .frame(width: 44, height: 44)
                    .background(Color.white)
                    .clipShape(Circle())
            }
            .accessibilityLabel("Benachrichtigungen")
        }
    }

    private var heroCard: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(alignment: .top, spacing: 16) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Heute brauchen 3 Pflanzen deine Pflege.")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(Color("DarkGreen"))
                        .fixedSize(horizontal: false, vertical: true)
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
                HomeMetric(value: "3", label: "offen")
                HomeMetric(value: "7", label: "Pflanzen")
                HomeMetric(value: "82%", label: "gesund")
            }
        }
        .padding(20)
        .background(Color.white.opacity(0.94))
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .shadow(color: Color("DarkGreen").opacity(0.14), radius: 20, x: 0, y: 12)
        .padding(.top, 8)
    }

    private var quickActions: some View {
        HStack(spacing: 12) {
            HomeActionButton(icon: "camera.fill", title: "Scan", subtitle: "Pflanze erkennen", tint: Color("HTWGreen"))
            HomeActionButton(icon: "plus", title: "Neu", subtitle: "Pflanze hinzufügen", tint: Color("HTWOrange"))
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
        .background(Color.white.opacity(0.90))
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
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
            HStack {
                Text("Heute")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(Color("DarkGreen"))
                Spacer()
                Button("Plan öffnen") {
                    // TODO: Switch to plan tab after tab routing is shared.
                }
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(Color("HTWGreen"))
            }
            VStack(spacing: 10) {
                ForEach(careTasks) { task in
                    HomeTaskRow(task: task)
                }
            }
        }
    }
}

private struct HomeCareTask: Identifiable {
    let id = UUID()
    let icon: String
    let title: String
    let subtitle: String
    let color: Color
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
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }
}

private struct HomeActionButton: View {
    let icon: String
    let title: String
    let subtitle: String
    let tint: Color

    var body: some View {
        Button {
            // TODO: Connect quick action.
        } label: {
            VStack(alignment: .leading, spacing: 10) {
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(tint)
                    .frame(width: 38, height: 38)
                    .background(tint.opacity(0.16))
                    .clipShape(Circle())
                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(.system(size: 17, weight: .bold))
                        .foregroundColor(Color("DarkGreen"))
                    Text(subtitle)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(Color("DarkGreen").opacity(0.62))
                        .lineLimit(2)
                        .minimumScaleFactor(0.82)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .background(Color.white.opacity(0.90))
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        }
    }
}

private struct HomeTaskRow: View {
    let task: HomeCareTask

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: task.icon)
                .font(.system(size: 17, weight: .bold))
                .foregroundColor(task.color)
                .frame(width: 42, height: 42)
                .background(task.color.opacity(0.16))
                .clipShape(Circle())
            VStack(alignment: .leading, spacing: 3) {
                Text(task.title)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(Color("DarkGreen"))
                Text(task.subtitle)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(Color("DarkGreen").opacity(0.58))
            }
            Spacer()
            Button {
                // TODO: Mark task as done once persistence exists.
            } label: {
                Image(systemName: "checkmark")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.white)
                    .frame(width: 34, height: 34)
                    .background(Color("DarkGreen"))
                    .clipShape(Circle())
            }
            .accessibilityLabel("\(task.title) erledigen")
        }
        .padding(14)
        .background(Color.white.opacity(0.90))
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }
}

#Preview {
    HomeView()
}
