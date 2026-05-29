//
//  WeatherService.swift
//  PlantCare
//
//  Created by Omid Mohammad on 23.05.26.
//

import Foundation
import CoreLocation

// Weather data model for the app
struct WeatherData {
    let temperature: Double
    let condition: String
    let icon: String
    let isRaining: Bool
    let isThunderstorm: Bool
}

// Service that fetches weather using Open-Meteo API (free, no key needed)
class WeatherService {

    // Fetch current weather for a location
    func fetchWeather(latitude: Double, longitude: Double) async throws -> WeatherData {
        let urlString = "https://api.open-meteo.com/v1/forecast?latitude=\(latitude)&longitude=\(longitude)&current=temperature_2m,weather_code,is_day"

        guard let url = URL(string: urlString) else {
            throw URLError(.badURL)
        }

        let (data, _) = try await URLSession.shared.data(from: url)
        let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        let current = json?["current"] as? [String: Any] ?? [:]

        let temperature = current["temperature_2m"] as? Double ?? 0
        let weatherCode = current["weather_code"] as? Int ?? 0
        let isDay = (current["is_day"] as? Int ?? 1) == 1

        let isRaining = [51, 53, 55, 61, 63, 65, 80, 81, 82].contains(weatherCode)
        let isThunderstorm = [95, 96, 99].contains(weatherCode)

        return WeatherData(
            temperature: temperature,
            condition: conditionText(code: weatherCode),
            icon: conditionIcon(code: weatherCode, isDay: isDay),
            isRaining: isRaining,
            isThunderstorm: isThunderstorm
        )
    }

    // Weather code to German description
    private func conditionText(code: Int) -> String {
        switch code {
        case 0: return "Klar"
        case 1, 2, 3: return "Teilweise bewölkt"
        case 45, 48: return "Nebel"
        case 51, 53, 55: return "Nieselregen"
        case 61, 63, 65: return "Regen"
        case 66, 67: return "Gefrierender Regen"
        case 71, 73, 75, 77: return "Schnee"
        case 80, 81, 82: return "Regenschauer"
        case 85, 86: return "Schneeschauer"
        case 95, 96, 99: return "Gewitter"
        default: return "Bewölkt"
        }
    }

    // Weather code to SF Symbol
    private func conditionIcon(code: Int, isDay: Bool) -> String {
        switch code {
        case 0: return isDay ? "sun.max.fill" : "moon.fill"
        case 1, 2, 3: return isDay ? "cloud.sun.fill" : "cloud.moon.fill"
        case 45, 48: return "cloud.fog.fill"
        case 51, 53, 55, 61, 63, 65: return "cloud.rain.fill"
        case 66, 67: return "cloud.sleet.fill"
        case 71, 73, 75, 77: return "cloud.snow.fill"
        case 80, 81, 82: return "cloud.heavyrain.fill"
        case 85, 86: return "cloud.snow.fill"
        case 95, 96, 99: return "cloud.bolt.fill"
        default: return "cloud.fill"
        }
    }
}
