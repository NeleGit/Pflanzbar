//
//  OpenPlantbookService.swift
//  PlantCare
//
//  Created by Omid Mohammad on 22.05.26.
//

import Foundation

// Service for fetching plant care values from Open Plantbook API
class OpenPlantbookService {
    typealias PlantDetail = (minLux: Int, maxLux: Int, minTemp: Int, maxTemp: Int, minHumid: Int, maxHumid: Int, minSoil: Int, maxSoil: Int, minSoilEc: Int, maxSoilEc: Int, imageURL: String?)

    private let baseURL = "https://open.plantbook.io/api/v1"
    private let cache = OpenPlantbookCache.shared

    enum OpenPlantbookError: Error {
        case invalidResponse
        case requestFailed(statusCode: Int, retryAfter: TimeInterval?)
    }

    // Get OAuth2 access token (cached until expiry)
    private func getToken() async throws -> String {
        if let rateLimitError = await cache.rateLimitError() {
            throw rateLimitError
        }

        // Return cached token if still valid
        if let token = await cache.accessToken() {
            return token
        }

        let url = URL(string: "\(baseURL)/token/")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")

        let body = "grant_type=client_credentials&client_id=\(APIKeys.plantbookClientId)&client_secret=\(APIKeys.plantbookClientSecret)"
        request.httpBody = body.data(using: .utf8)

        let (data, response) = try await URLSession.shared.data(for: request)
        try await validate(data: data, response: response)

        let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]

        guard let token = json?["access_token"] as? String else {
            throw URLError(.userAuthenticationRequired)
        }

        // Cache token slightly shorter than the API expiry to avoid unnecessary token requests.
        let expiresIn = json?["expires_in"] as? TimeInterval ?? 3600
        await cache.storeAccessToken(token, expiresIn: max(60, expiresIn - 60))
        return token
    }

    // Search for a plant by name
    func search(query: String) async throws -> [PlantbookSearchResult] {
        let trimmedQuery = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmedQuery.count >= 3 else { return [] }

        if let rateLimitError = await cache.rateLimitError() {
            throw rateLimitError
        }

        let cacheKey = normalizedCacheKey(trimmedQuery)
        if let cachedResults = await cache.searchResults(for: cacheKey) {
            return cachedResults
        }

        let token = try await getToken()
        var components = URLComponents(string: "\(baseURL)/plant/search")!
        components.queryItems = [
            URLQueryItem(name: "alias", value: trimmedQuery),
            URLQueryItem(name: "limit", value: "10")
        ]

        var request = URLRequest(url: components.url!)
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")

        let (data, response) = try await URLSession.shared.data(for: request)
        try await validate(data: data, response: response)

        let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        let results = json?["results"] as? [[String: Any]] ?? []
        let mappedResults: [PlantbookSearchResult] = results.compactMap { item -> PlantbookSearchResult? in
            guard let pid = item["pid"] as? String, !pid.isEmpty else { return nil }

            return PlantbookSearchResult(
                pid: pid,
                displayName: item["display_pid"] as? String ?? pid
            )
        }

        await cache.storeSearchResults(mappedResults, for: cacheKey)
        return mappedResults
    }

    // Get detailed care values for a specific plant
    func getDetail(pid: String) async throws -> PlantDetail {
        let trimmedPID = pid.trimmingCharacters(in: .whitespacesAndNewlines)
        let cacheKey = normalizedCacheKey(trimmedPID)

        if let rateLimitError = await cache.rateLimitError() {
            throw rateLimitError
        }

        if let cachedDetail = await cache.detail(for: cacheKey) {
            return cachedDetail
        }

        let token = try await getToken()
        let encoded = trimmedPID.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? trimmedPID
        let url = URL(string: "\(baseURL)/plant/detail/\(encoded)/")!

        var request = URLRequest(url: url)
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")

        let (data, response) = try await URLSession.shared.data(for: request)
        try await validate(data: data, response: response)

        let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] ?? [:]
        let detail: PlantDetail = (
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

        await cache.storeDetail(detail, for: cacheKey)
        return detail
    }

    private func normalizedCacheKey(_ value: String) -> String {
        value.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: .current)
    }

    private func validate(data: Data, response: URLResponse) async throws {
        guard let httpResponse = response as? HTTPURLResponse else {
            throw OpenPlantbookError.invalidResponse
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            let retryAfter = retryAfterSeconds(from: data)
            if httpResponse.statusCode == 429, let retryAfter {
                await cache.storeRateLimit(until: Date().addingTimeInterval(retryAfter))
            }
            throw OpenPlantbookError.requestFailed(statusCode: httpResponse.statusCode, retryAfter: retryAfter)
        }
    }

    private func retryAfterSeconds(from data: Data) -> TimeInterval? {
        guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let errors = json["errors"] as? [[String: Any]],
              let detail = errors.first?["detail"] as? String else {
            return nil
        }

        let pattern = #"Expected available in ([0-9]+) seconds"#
        guard let regex = try? NSRegularExpression(pattern: pattern),
              let match = regex.firstMatch(in: detail, range: NSRange(detail.startIndex..., in: detail)),
              let range = Range(match.range(at: 1), in: detail) else {
            return nil
        }

        return TimeInterval(detail[range])
    }
}

private actor OpenPlantbookCache {
    static let shared = OpenPlantbookCache()

    private let searchCacheDuration: TimeInterval = 30 * 60
    private let detailCacheDuration: TimeInterval = 24 * 60 * 60
    private var token: (value: String, expiry: Date)?
    private var rateLimitedUntil: Date?
    private var searchCache: [String: (value: [PlantbookSearchResult], storedAt: Date)] = [:]
    private var detailCache: [String: (value: OpenPlantbookService.PlantDetail, storedAt: Date)] = [:]

    func accessToken() -> String? {
        guard let token, Date() < token.expiry else {
            self.token = nil
            return nil
        }

        return token.value
    }

    func storeAccessToken(_ token: String, expiresIn: TimeInterval) {
        self.token = (value: token, expiry: Date().addingTimeInterval(expiresIn))
    }

    func rateLimitError() -> OpenPlantbookService.OpenPlantbookError? {
        guard let rateLimitedUntil else { return nil }

        let remainingSeconds = rateLimitedUntil.timeIntervalSinceNow
        guard remainingSeconds > 0 else {
            self.rateLimitedUntil = nil
            return nil
        }

        return .requestFailed(statusCode: 429, retryAfter: remainingSeconds)
    }

    func storeRateLimit(until date: Date) {
        rateLimitedUntil = date
    }

    func searchResults(for key: String) -> [PlantbookSearchResult]? {
        guard let cachedValue = searchCache[key] else { return nil }

        if Date().timeIntervalSince(cachedValue.storedAt) > searchCacheDuration {
            searchCache[key] = nil
            return nil
        }

        return cachedValue.value
    }

    func storeSearchResults(_ results: [PlantbookSearchResult], for key: String) {
        searchCache[key] = (value: results, storedAt: Date())
    }

    func detail(for key: String) -> OpenPlantbookService.PlantDetail? {
        guard let cachedValue = detailCache[key] else { return nil }

        if Date().timeIntervalSince(cachedValue.storedAt) > detailCacheDuration {
            detailCache[key] = nil
            return nil
        }

        return cachedValue.value
    }

    func storeDetail(_ detail: OpenPlantbookService.PlantDetail, for key: String) {
        detailCache[key] = (value: detail, storedAt: Date())
    }
}
