//
//  PlantDetailView.swift
//  PlantCare
//
//  Created by Omid Mohammad on 22.05.26.
//

import SwiftUI

// Detail view: Shows full Wikipedia info about a plant
struct PlantDetailView: View {
    let pageId: Int
    let plantName: String

    @State private var detail: WikiPlantDetail?
    @State private var isLoading: Bool = true

    private let service = WikipediaService()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                // Plant image from Wikipedia
                if let imageURL = detail?.imageURL, let url = URL(string: imageURL) {
                    AsyncImage(url: url) { image in
                        image
                            .resizable()
                            .scaledToFill()
                            .frame(maxWidth: .infinity, maxHeight: 250)
                            .clipped()
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    } placeholder: {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color("Sand").opacity(0.5))
                            .frame(height: 200)
                            .overlay(ProgressView())
                    }
                }

                // Plant description
                if isLoading {
                    ProgressView("Lade Informationen...")
                        .padding()
                } else if let detail = detail {
                    Text(detail.extract)
                        .font(.system(size: 15, weight: .regular))
                        .foregroundColor(Color("DarkGreen"))
                        .lineSpacing(4)
                } else {
                    Text("Keine Informationen gefunden.")
                        .foregroundColor(Color("DarkGreen").opacity(0.5))
                }
            }
            .padding(20)
            .padding(.bottom, 100)
        }
        .background(BackgroundView())
        .navigationTitle(plantName)
        .navigationBarTitleDisplayMode(.large)
        .task {
            await loadDetail()
        }
    }

    // Fetch detail from Wikipedia API
    private func loadDetail() async {
        do {
            detail = try await service.getDetail(pageId: pageId)
        } catch {
            detail = WikiPlantDetail(title: plantName, extract: "Fehler beim Laden: \(error.localizedDescription)", cultivationText: nil, imageURL: nil)
        }
        isLoading = false
    }
}

#Preview {
    NavigationStack {
        PlantDetailView(pageId: 30966, plantName: "Monstera")
    }
}
