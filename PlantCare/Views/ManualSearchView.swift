//
//  ManualSearchView.swift
//  PlantCare
//
//  Created by Omid Mohammad on 22.05.26.
//

import SwiftUI

// Manual search sheet: User types a plant name and sees suggestions from Plantbook
struct ManualSearchView: View {
    // User input
    @State private var searchText: String = ""
    // Search results from Plantbook (only plants)
    @State private var results: [PlantbookSearchResult] = []
    // Loading states
    @State private var isSearching: Bool = false
    @State private var isLoadingDetail: Bool = false
    // Navigation to plant card
    @State private var navigateToCard: Bool = false
    // Plant card data
    @State private var cardPlantName: String = ""
    @State private var cardScientificName: String = ""
    @State private var cardImageURL: String?
    @State private var cardDescription: String = ""
    @State private var cardCultivationText: String?
    @State private var cardWikiURL: String?
    @State private var careMinLux: Int?
    @State private var careMaxLux: Int?
    @State private var careMinTemp: Int?
    @State private var careMaxTemp: Int?
    @State private var careMinHumid: Int?
    @State private var careMaxHumid: Int?
    @State private var careMaxSoilMoist: Int?
    // Dismiss the sheet
    @Environment(\.dismiss) private var dismiss

    private let plantbookService = OpenPlantbookService()
    private let wikiService = WikipediaService()

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Search input field
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(Color("DarkGreen").opacity(0.5))
                    TextField("Pflanzenname eingeben...", text: $searchText)
                        .onSubmit {
                            searchPlant()
                        }
                    if !searchText.isEmpty {
                        Button {
                            searchText = ""
                            results = []
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(Color("DarkGreen").opacity(0.4))
                        }
                    }
                }
                .padding()
                .glassBox(cornerRadius: 14)
                .padding(.horizontal, 20)
                .padding(.top, 12)

                // Search button
                Button {
                    searchPlant()
                } label: {
                    Text("Suchen")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(Color("HTWGreen"))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)
                .disabled(searchText.isEmpty)
                .opacity(searchText.isEmpty ? 0.5 : 1.0)

                // Loading indicators
                if isSearching {
                    ProgressView("Suche läuft...")
                        .padding(.top, 20)
                }

                if isLoadingDetail {
                    ProgressView("Lade Pflanzeninfos...")
                        .padding(.top, 20)
                }

                // Results list (only plants from Plantbook)
                if !results.isEmpty && !isLoadingDetail {
                    List(results) { result in
                        Button {
                            loadFullDetail(result: result)
                        } label: {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(result.displayName)
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(Color("DarkGreen"))
                                Text(result.pid)
                                    .font(.system(size: 13))
                                    .foregroundColor(Color("DarkGreen").opacity(0.6))
                            }
                            .padding(.vertical, 4)
                        }
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                }

                // No results message
                if !isSearching && results.isEmpty && !searchText.isEmpty && !isLoadingDetail {
                    VStack(spacing: 8) {
                        Text("Keine Pflanzen gefunden")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(Color("DarkGreen").opacity(0.6))
                        Text("Versuche einen anderen Namen (z.B. \"Monstera\")")
                            .font(.system(size: 13))
                            .foregroundColor(Color("DarkGreen").opacity(0.4))
                    }
                    .padding(.top, 30)
                }

                Spacer()
            }
            .navigationTitle("Manuelle Suche")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Fertig") {
                        dismiss()
                    }
                }
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Fertig") {
                        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                    }
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(Color("HTWGreen"))
                }
            }
            // Navigate to plant card (with back button)
            .navigationDestination(isPresented: $navigateToCard) {
                PlantCardView(
                    plantName: cardPlantName,
                    scientificName: cardScientificName,
                    imageURL: cardImageURL,
                    description: cardDescription,
                    cultivationText: cardCultivationText,
                    wikiURL: cardWikiURL,
                    minLux: careMinLux,
                    maxLux: careMaxLux,
                    minTemp: careMinTemp,
                    maxTemp: careMaxTemp,
                    minHumidity: careMinHumid,
                    maxHumidity: careMaxHumid,
                    maxSoilMoist: careMaxSoilMoist
                )
            }
        }
    }

    // Search Plantbook for plant suggestions (only real plants)
    private func searchPlant() {
        guard !searchText.isEmpty else { return }
        isSearching = true
        results = []

        Task {
            do {
                results = try await plantbookService.search(query: searchText)
            } catch {
                print("[ManualSearch] Plantbook search error: \(error)")
                results = []
            }
            isSearching = false
        }
    }

    // Load Plantbook detail + Wikipedia text, then navigate to card
    private func loadFullDetail(result: PlantbookSearchResult) {
        isLoadingDetail = true
        resetCardData()

        Task {
            // Fetch Plantbook care values
            do {
                let care = try await plantbookService.getDetail(pid: result.pid)
                careMinLux = care.minLux
                careMaxLux = care.maxLux
                careMinTemp = care.minTemp
                careMaxTemp = care.maxTemp
                careMinHumid = care.minHumid
                careMaxHumid = care.maxHumid
                careMaxSoilMoist = care.maxSoil
                cardImageURL = care.imageURL
            } catch {
                print("[ManualSearch] Plantbook detail error: \(error)")
            }

            // Set plant name
            cardPlantName = result.displayName
            cardScientificName = result.pid

            // Fetch Wikipedia description
            let wikiResults = try? await wikiService.search(query: result.displayName)
            if let firstWiki = wikiResults?.first {
                let detail = try? await wikiService.getDetail(pageId: firstWiki.pageId)
                cardDescription = detail?.extract ?? "Keine Beschreibung verfügbar."
                cardCultivationText = detail?.cultivationText
                cardWikiURL = "https://en.wikipedia.org/wiki/\(firstWiki.title.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? firstWiki.title)"
            } else {
                cardDescription = "Keine Wikipedia-Beschreibung gefunden."
                cardCultivationText = nil
            }

            isLoadingDetail = false
            navigateToCard = true
        }
    }

    private func resetCardData() {
        cardPlantName = ""
        cardScientificName = ""
        cardImageURL = nil
        cardDescription = ""
        cardCultivationText = nil
        cardWikiURL = nil
        careMinLux = nil
        careMaxLux = nil
        careMinTemp = nil
        careMaxTemp = nil
        careMinHumid = nil
        careMaxHumid = nil
        careMaxSoilMoist = nil
    }
}

#Preview {
    ManualSearchView()
}
