//
//  WikipediaService.swift
//  PlantCare
//
//  Created by Omid Mohammad on 22.05.26.
//

import Foundation

// Model for a Wikipedia search result
struct WikiSearchResult: Identifiable {
    let id = UUID()
    let title: String
    let description: String
    let pageId: Int
}

// Model for detailed plant info from Wikipedia
struct WikiPlantDetail {
    let title: String
    let extract: String
    let cultivationText: String?
    let imageURL: String?
}

// Service that communicates with the Wikipedia API (English)
class WikipediaService {
    private let userAgent = "PlantCareApp/1.0 (iOS; Uni-Projekt HTW Berlin)"

    // Search for plants by name (English Wikipedia)
    func search(query: String) async throws -> [WikiSearchResult] {
        let encoded = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? query
        let urlString = "https://en.wikipedia.org/w/api.php?action=query&list=search&srsearch=\(encoded)&format=json&srlimit=8"

        guard let url = URL(string: urlString) else { return [] }

        var request = URLRequest(url: url)
        request.setValue(userAgent, forHTTPHeaderField: "User-Agent")

        let (data, _) = try await URLSession.shared.data(for: request)
        let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        let queryResult = json?["query"] as? [String: Any]
        let searchResults = queryResult?["search"] as? [[String: Any]] ?? []

        return searchResults.map { item in
            WikiSearchResult(
                title: item["title"] as? String ?? "",
                description: (item["snippet"] as? String ?? "").replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression),
                pageId: item["pageid"] as? Int ?? 0
            )
        }
    }

    // Get detailed info for a specific page (English Wikipedia, full text)
    func getDetail(pageId: Int) async throws -> WikiPlantDetail {
        // Use English Wikipedia for more plant content
        let urlString = "https://en.wikipedia.org/w/api.php?action=query&pageids=\(pageId)&prop=extracts|pageimages&explaintext=1&piprop=original&pithumbsize=500&format=json&redirects=1"

        guard let url = URL(string: urlString) else {
            return WikiPlantDetail(title: "", extract: "", cultivationText: nil, imageURL: nil)
        }

        var request = URLRequest(url: url)
        request.setValue(userAgent, forHTTPHeaderField: "User-Agent")

        let (data, _) = try await URLSession.shared.data(for: request)
        let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        let queryResult = json?["query"] as? [String: Any]
        let pages = queryResult?["pages"] as? [String: Any] ?? [:]
        let page = pages["\(pageId)"] as? [String: Any] ?? [:]

        let title = page["title"] as? String ?? ""
        let extract = page["extract"] as? String ?? "Keine Beschreibung verfügbar."
        let original = page["original"] as? [String: Any]
        let imageURL = original?["source"] as? String

        // Extract relevant sections for plant care
        let cultivationText = extractSection(from: extract, section: "Cultivation")
            ?? extractSection(from: extract, section: "Care")
            ?? extractSection(from: extract, section: "Growing")
            ?? extractSection(from: extract, section: "Culture")

        // Build a useful description: intro only (cultivation is separate)
        let intro = extractIntro(from: extract)
        let usefulText = intro

        return WikiPlantDetail(title: title, extract: usefulText, cultivationText: cultivationText, imageURL: imageURL)
    }

    // Get cultivation text from English Wikipedia by scientific name
    func getCultivation(scientificName: String) async throws -> String? {
        let encoded = scientificName.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? scientificName
        let urlString = "https://en.wikipedia.org/w/api.php?action=query&titles=\(encoded)&prop=extracts|pageimages&explaintext=1&pithumbsize=500&format=json&redirects=1"

        guard let url = URL(string: urlString) else { return nil }

        var request = URLRequest(url: url)
        request.setValue(userAgent, forHTTPHeaderField: "User-Agent")

        let (data, _) = try await URLSession.shared.data(for: request)
        let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        let queryResult = json?["query"] as? [String: Any]
        let pages = queryResult?["pages"] as? [String: Any] ?? [:]

        // Get the first page (we don't know the page ID)
        guard let page = pages.values.first as? [String: Any],
              let extract = page["extract"] as? String else {
            return nil
        }

        return extractSection(from: extract, section: "Cultivation")
    }

    // Helper: Extract the intro (text before the first == section ==)
    private func extractIntro(from text: String) -> String {
        var intro: String
        if let firstSection = text.range(of: "\n== ", options: .caseInsensitive) {
            intro = String(text[..<firstSection.lowerBound]).trimmingCharacters(in: .whitespacesAndNewlines)
        } else {
            intro = text
        }
        // Clean up empty or pronunciation-only parentheses like "() " or "( ) "
        intro = intro.replacingOccurrences(of: "\\s*\\([^)]*[/ˈˌæɑːɒɔəɛɪiʊuːŋθðʃʒ]+[^)]*\\)", with: "", options: .regularExpression)
        intro = intro.replacingOccurrences(of: "\\s*\\(\\s*\\)", with: "", options: .regularExpression)
        // Clean up double spaces left behind
        intro = intro.replacingOccurrences(of: "  ", with: " ")
        return intro.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    // Helper: Extract a specific section from Wikipedia plain text
    private func extractSection(from text: String, section: String) -> String? {
        let pattern = "== \(section) ==\n"
        guard let startRange = text.range(of: pattern, options: .caseInsensitive) else { return nil }

        let afterSection = text[startRange.upperBound...]

        // Find the next section header
        if let nextSection = afterSection.range(of: "\n== ", options: .caseInsensitive) {
            let sectionText = String(afterSection[..<nextSection.lowerBound])
            return sectionText.trimmingCharacters(in: .whitespacesAndNewlines)
        }

        // No next section, return everything after
        return String(afterSection).trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
