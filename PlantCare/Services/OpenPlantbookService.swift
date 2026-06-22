//
//  OpenPlantbookService.swift
//  PlantCare
//
//  Created by Omid Mohammad on 22.05.26.
//

import Foundation

// Service for fetching plant care values from Open Plantbook API
class OpenPlantbookService {
    private let baseURL = "https://open.plantbook.io/api/v1"

    // Cached token
    private var accessToken: String?
    private var tokenExpiry: Date?

    // Get OAuth2 access token (cached until expiry)
    private func getToken() async throws -> String {
        // Return cached token if still valid
        if let token = accessToken, let expiry = tokenExpiry, Date() < expiry {
            return token
        }

        let url = URL(string: "\(baseURL)/token/")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")

        let body = "grant_type=client_credentials&client_id=\(APIKeys.plantbookClientId)&client_secret=\(APIKeys.plantbookClientSecret)"
        request.httpBody = body.data(using: .utf8)

        let (data, _) = try await URLSession.shared.data(for: request)
        let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]

        guard let token = json?["access_token"] as? String else {
            throw URLError(.userAuthenticationRequired)
        }

        // Cache token for 1 hour
        accessToken = token
        tokenExpiry = Date().addingTimeInterval(3600)
        return token
    }

    // Search for a plant by name
    func search(query: String) async throws -> [PlantbookSearchResult] {
        let token = try await getToken()
        let encoded = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? query
        let url = URL(string: "\(baseURL)/plant/search?alias=\(encoded)&limit=10")!

        var request = URLRequest(url: url)
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")

        let (data, _) = try await URLSession.shared.data(for: request)
        let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        let results = json?["results"] as? [[String: Any]] ?? []

        return results.map { item in
            PlantbookSearchResult(
                pid: item["pid"] as? String ?? "",
                displayName: item["display_pid"] as? String ?? ""
            )
        }
    }

    // Get detailed care values for a specific plant
    func getDetail(pid: String) async throws -> (minLux: Int, maxLux: Int, minTemp: Int, maxTemp: Int, minHumid: Int, maxHumid: Int, minSoil: Int, maxSoil: Int, minSoilEc: Int, maxSoilEc: Int, imageURL: String?) {
        let token = try await getToken()
        let encoded = pid.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? pid
        let url = URL(string: "\(baseURL)/plant/detail/\(encoded)/")!

        var request = URLRequest(url: url)
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")

        let (data, _) = try await URLSession.shared.data(for: request)
        let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] ?? [:]

        return (
            minLux: json["min_light_lux"] as? Int ?? 0,
            maxLux: json["max_light_lux"] as? Int ?? 0,
            minTemp: json["min_temp"] as? Int ?? 0,
            maxTemp: json["max_temp"] as? Int ?? 0,
            minHumid: json["min_env_humid"] as? Int ?? 0,
            maxHumid: json["max_env_humid"] as? Int ?? 0,
            minSoil: json["min_soil_moist"] as? Int ?? 0,
            maxSoil: json["max_soil_moist"] as? Int ?? 0,
            minSoilEc: json["min_soil_ec"] as? Int ?? 0,
            maxSoilEc: json["max_soil_ec"] as? Int ?? 0,
            imageURL: json["image_url"] as? String
        )
    }
}
