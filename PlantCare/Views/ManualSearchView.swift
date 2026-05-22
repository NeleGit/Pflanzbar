//
//  ManualSearchView.swift
//  PlantCare
//
//  Created by Omid Mohammad on 22.05.26.
//

import SwiftUI

// Manual search sheet: User types a plant name and sees suggestions
struct ManualSearchView: View {
    // User input
    @State private var searchText: String = ""
    // Search results from Wikipedia
    @State private var results: [WikiSearchResult] = []
    // Loading state
    @State private var isLoading: Bool = false
    // Selected plant for the detail sheet
    @State private var selectedResult: WikiSearchResult?
    @State private var plantDetail: WikiPlantDetail?
    @State private var showPlantCard: Bool = false
    // Dismiss the sheet
    @Environment(\.dismiss) private var dismiss

    private let service = WikipediaService()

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
                    // Clear button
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
                .background(Color("Sand").opacity(0.8))
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .padding(.horizontal, 20)
                .padding(.top, 12)

                // Search button
                Button {
                    searchPlant()
                } label: {
                    Text("Suchen")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundColor(Color("Sand"))
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color("DarkGreen"))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)
                .disabled(searchText.isEmpty)
                .opacity(searchText.isEmpty ? 0.5 : 1.0)

                // Loading indicator
                if isLoading {
                    ProgressView("Suche läuft...")
                        .padding(.top, 20)
                }

                // Results list (suggestions)
                if !results.isEmpty {
                    List(results) { result in
                        Button {
                            loadAndShowDetail(result: result)
                        } label: {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(result.title)
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(Color("DarkGreen"))
                                Text(result.description)
                                    .font(.system(size: 13))
                                    .foregroundColor(Color("DarkGreen").opacity(0.6))
                                    .lineLimit(2)
                            }
                            .padding(.vertical, 4)
                        }
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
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
            }
            // Plant card sheet
            .sheet(isPresented: $showPlantCard) {
                if let detail = plantDetail {
                    PlantCardSheet(
                        plantName: detail.title,
                        scientificName: detail.title,
                        imageURL: detail.imageURL,
                        description: detail.extract,
                        wikiURL: "https://de.wikipedia.org/wiki/\(detail.title.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? detail.title)"
                    )
                }
            }
        }
    }

    // Call Wikipedia API to search for suggestions
    private func searchPlant() {
        guard !searchText.isEmpty else { return }
        isLoading = true
        results = []

        Task {
            do {
                let searchResults = try await service.search(query: searchText)
                results = searchResults
            } catch {
                results = []
            }
            isLoading = false
        }
    }

    // Load detail and show the plant card sheet
    private func loadAndShowDetail(result: WikiSearchResult) {
        Task {
            do {
                plantDetail = try await service.getDetail(pageId: result.pageId)
                showPlantCard = true
            } catch {
                plantDetail = WikiPlantDetail(title: result.title, extract: "Fehler beim Laden.", cultivationText: nil, imageURL: nil)
                showPlantCard = true
            }
        }
    }
}

#Preview {
    ManualSearchView()
}
