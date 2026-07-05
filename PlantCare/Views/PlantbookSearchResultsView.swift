//
//  PlantbookSearchResultsView.swift
//  PlantCare
//

import SwiftUI

struct PlantbookSearchResultsView: View {
    let query: String
    let wishlistItems: [WishlistPlantItem]
    let onToggleWishlist: (PlantbookSearchResult, String?) -> Void
    let onOpenDetail: (PlantbookSearchResult, String?) -> Void

    @State private var results: [PlantbookSearchResult] = []
    @State private var imageURLs: [String: String] = [:]
    @State private var loadingImagePIDs: Set<String> = []
    @State private var isSearching: Bool = false
    @State private var errorMessage: String?

    private let plantbookService = OpenPlantbookService()
    private let wikipediaService = WikipediaService()

    private var trimmedQuery: String {
        query.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 8) {
                Text("Suchergebnisse")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(Color("DarkGreen"))

                if isSearching {
                    ProgressView()
                        .scaleEffect(0.78)
                        .tint(Color("HTWGreen"))
                }
            }

            if let errorMessage {
                Text(errorMessage)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(Color("DarkGreen").opacity(0.62))
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(18)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .glassBox(cornerRadius: 8)
            } else if isSearching && results.isEmpty {
                VStack(spacing: 10) {
                    ProgressView()
                        .tint(Color("HTWGreen"))
                    Text("Pflanzen werden gesucht...")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Color("DarkGreen").opacity(0.62))
                }
                .frame(maxWidth: .infinity)
                .padding(24)
                .glassBox(cornerRadius: 8)
            } else if results.isEmpty {
                VStack(spacing: 10) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 28, weight: .semibold))
                        .foregroundColor(Color("HTWGreen"))

                    Text("Keine Pflanzen gefunden")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(Color("DarkGreen"))

                    Text("Versuche einen anderen botanischen oder deutschen Namen.")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(Color("DarkGreen").opacity(0.58))
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(24)
                .glassBox(cornerRadius: 8)
            } else {
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)], spacing: 16) {
                    ForEach(results) { result in
                        PlantbookSearchResultCard(
                            result: result,
                            imageURL: imageURLs[result.pid],
                            isOnWishlist: isOnWishlist(result),
                            onToggleWishlist: { onToggleWishlist(result, imageURLs[result.pid]) },
                            onOpenDetail: { onOpenDetail(result, imageURLs[result.pid]) },
                            onLoadPreviewImage: { await loadImage(for: result) }
                        )
                    }
                }
            }
        }
        .task(id: trimmedQuery) {
            await updateSearch(for: trimmedQuery)
        }
    }

    private func isOnWishlist(_ result: PlantbookSearchResult) -> Bool {
        wishlistItems.contains { item in
            item.scientificName.caseInsensitiveCompare(result.pid) == .orderedSame
                || item.plantName.caseInsensitiveCompare(result.displayName) == .orderedSame
        }
    }

    private func updateSearch(for query: String) async {
        guard !query.isEmpty else {
            await MainActor.run {
                results = []
                errorMessage = nil
                isSearching = false
            }
            return
        }

        await MainActor.run {
            isSearching = true
            errorMessage = nil
        }

        try? await Task.sleep(for: .milliseconds(350))
        guard !Task.isCancelled else { return }

        do {
            let searchResults = try await plantbookService.search(query: query)
            guard !Task.isCancelled else { return }

            await MainActor.run {
                results = searchResults
                isSearching = false
            }
        } catch {
            guard !Task.isCancelled else { return }

            await MainActor.run {
                results = []
                errorMessage = searchErrorMessage(for: error)
                isSearching = false
            }
        }
    }

    private func searchErrorMessage(for error: Error) -> String {
        if case OpenPlantbookService.OpenPlantbookError.requestFailed(let statusCode, let retryAfter) = error,
           statusCode == 429 {
            if let retryAfter {
                let minutes = max(1, Int(ceil(retryAfter / 60)))
                return "Die Pflanzensuche hat gerade zu viele Anfragen erhalten. Bitte versuche es in ca. \(minutes) Minuten noch einmal."
            }

            return "Die Pflanzensuche hat gerade zu viele Anfragen erhalten. Bitte warte kurz und versuche es später noch einmal."
        }

        return "Die Pflanzensuche ist gerade nicht erreichbar. Bitte versuche es gleich noch einmal."
    }

    private func loadImage(for result: PlantbookSearchResult) async {
        let shouldLoad = await MainActor.run {
            guard imageURLs[result.pid] == nil,
                  !loadingImagePIDs.contains(result.pid) else {
                return false
            }

            loadingImagePIDs.insert(result.pid)
            return true
        }

        guard shouldLoad else { return }

        var imageURL: String?

        if let detail = try? await plantbookService.getDetail(pid: result.pid) {
            imageURL = detail.imageURL
        }

        if imageURL == nil,
           let wikiResult = (try? await wikipediaService.search(query: result.displayName))?.first,
           let wikiDetail = try? await wikipediaService.getDetail(pageId: wikiResult.pageId) {
            imageURL = wikiDetail.imageURL
        }

        await MainActor.run {
            if let imageURL {
                imageURLs[result.pid] = imageURL
            }

            loadingImagePIDs.remove(result.pid)
        }
    }
}

private struct PlantbookSearchResultCard: View {
    let result: PlantbookSearchResult
    let imageURL: String?
    let isOnWishlist: Bool
    let onToggleWishlist: () -> Void
    let onOpenDetail: () -> Void
    let onLoadPreviewImage: () async -> Void

    private var resultImage: some View {
        GeometryReader { proxy in
            Group {
                if let imageURL, let url = URL(string: imageURL) {
                    AsyncImage(url: url) { phase in
                        switch phase {
                        case .empty:
                            PlantbookSearchArtwork(symbol: "leaf.fill", color: Color("HTWGreen"))
                                .overlay(ProgressView().tint(Color("HTWGreen")))
                        case .success(let image):
                            image
                                .resizable()
                                .scaledToFill()
                                .frame(width: proxy.size.width, height: proxy.size.height)
                                .clipped()
                        case .failure:
                            PlantbookSearchArtwork(symbol: "leaf.fill", color: Color("HTWGreen"))
                        @unknown default:
                            PlantbookSearchArtwork(symbol: "leaf.fill", color: Color("HTWGreen"))
                        }
                    }
                } else {
                    PlantbookSearchArtwork(symbol: "leaf.fill", color: Color("HTWGreen"))
                }
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
            .clipped()
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            resultImage
                .frame(maxWidth: .infinity)
                .frame(height: 110)
                .clipped()
                .overlay(alignment: .topTrailing) {
                    Button(action: onToggleWishlist) {
                        Circle()
                            .fill(.ultraThinMaterial)
                            .frame(width: 32, height: 32)
                            .overlay {
                                Image(systemName: isOnWishlist ? "heart.fill" : "heart")
                                    .font(.system(size: 14, weight: .bold))
                                    .foregroundColor(isOnWishlist ? .red.opacity(0.72) : Color("DarkGreen").opacity(0.42))
                            }
                            .shadow(color: Color("DarkGreen").opacity(0.08), radius: 6, x: 0, y: 3)
                    }
                    .buttonStyle(.plain)
                    .padding(8)
                }

            VStack(alignment: .leading, spacing: 5) {
                Text(result.displayName.isEmpty ? result.pid : result.displayName)
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(Color("DarkGreen"))
                    .lineLimit(2)
                    .minimumScaleFactor(0.76)

                Text(result.pid)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(Color("DarkGreen").opacity(0.58))
                    .lineLimit(1)
                    .truncationMode(.tail)

                Label("Open Plantbook", systemImage: "leaf")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundColor(Color("HTWGreen"))
                    .lineLimit(1)
            }
            .padding(10)
            .frame(maxWidth: .infinity, minHeight: 94, alignment: .topLeading)
            .background(.ultraThinMaterial)
        }
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .shadow(color: Color("DarkGreen").opacity(0.08), radius: 8, x: 0, y: 5)
        .contentShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .onTapGesture(perform: onOpenDetail)
        .task {
            await onLoadPreviewImage()
        }
    }
}

private struct PlantbookSearchArtwork: View {
    let symbol: String
    let color: Color

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [color.opacity(0.18), color.opacity(0.06)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            Image(systemName: symbol)
                .font(.system(size: 32, weight: .bold))
                .foregroundColor(color.opacity(0.78))
        }
    }
}
