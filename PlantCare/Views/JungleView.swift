//
//  JungleView.swift
//  PlantCare
//
//  Created by Omid Mohammad on 11.05.26.
//

import SwiftData
import SwiftUI

// Discover screen: plant inspiration and wishlist
struct JungleView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \WishlistPlantItem.addedAt, order: .reverse) private var wishlistItems: [WishlistPlantItem]
    @Query private var collectionItems: [CollectionPlantItem]

    @State private var selectedSection: DiscoverSection = .wishlist
    @State private var searchText: String = ""

    private var filteredWishlistItems: [WishlistPlantItem] {
        let trimmedSearch = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedSearch.isEmpty else { return wishlistItems }

        return wishlistItems.filter { item in
            item.plantName.localizedCaseInsensitiveContains(trimmedSearch)
                || item.scientificName.localizedCaseInsensitiveContains(trimmedSearch)
        }
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                headerSection
                sectionTabs

                switch selectedSection {
                case .all:
                    allPlantsPlaceholder
                case .wishlist:
                    wishlistContent
                case .tips:
                    tipsPlaceholder
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 54)
            .padding(.bottom, 118)
        }
        .background(BackgroundView())
    }

    private var headerSection: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 8) {
                    Text("Entdecken")
                        .font(.system(size: 34, weight: .bold))
                        .foregroundColor(.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.82)

                    Image(systemName: "leaf.fill")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(Color("HTWGreen"))
                }

                Text("Inspiration für deine Pflanzenreise.")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(Color("DarkGreen").opacity(0.62))
            }

            Spacer()

            Button {
                selectedSection = .wishlist
            } label: {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundColor(Color("DarkGreen"))
                    .frame(width: 50, height: 50)
                    .background(Color.white.opacity(0.72))
                    .clipShape(Circle())
                    .shadow(color: Color("DarkGreen").opacity(0.08), radius: 10, x: 0, y: 6)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Suche öffnen")
        }
    }

    private var sectionTabs: some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                ForEach(DiscoverSection.allCases) { section in
                    Button {
                        selectedSection = section
                    } label: {
                        VStack(spacing: 10) {
                            Text(section.title)
                                .font(.system(size: 15, weight: selectedSection == section ? .bold : .semibold))
                                .foregroundColor(selectedSection == section ? Color("DarkGreen") : Color("DarkGreen").opacity(0.52))
                                .lineLimit(1)
                                .minimumScaleFactor(0.75)

                            Rectangle()
                                .fill(selectedSection == section ? Color("HTWGreen") : Color.clear)
                                .frame(height: 2)
                        }
                    }
                    .buttonStyle(.plain)
                    .frame(maxWidth: .infinity)
                }
            }

            Divider()
                .background(Color("DarkGreen").opacity(0.12))
        }
        .padding(.top, 18)
    }

    private var searchField: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 17, weight: .medium))
                .foregroundColor(Color("DarkGreen").opacity(0.45))

            TextField("Wunschliste durchsuchen...", text: $searchText)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(Color("DarkGreen"))
                .textInputAutocapitalization(.never)
                .disableAutocorrection(true)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .glassBox(cornerRadius: 8)
    }

    private var wishlistContent: some View {
        VStack(alignment: .leading, spacing: 18) {
            searchField

            HStack(spacing: 8) {
                Image(systemName: "heart.fill")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundColor(Color("HTWGreen"))

                Text("Deine Wunschliste")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(Color("DarkGreen"))
            }

            if filteredWishlistItems.isEmpty {
                wishlistEmptyState
            } else {
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)], spacing: 16) {
                    ForEach(filteredWishlistItems) { item in
                        WishlistPlantCard(
                            item: item,
                            onDelete: { deleteFromWishlist(item) },
                            onMoveToCollection: { moveToCollection(item) }
                        )
                    }
                }

                wishlistCategories
            }

            discoverMoreCard
        }
    }

    private var wishlistEmptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "heart")
                .font(.system(size: 36, weight: .medium))
                .foregroundColor(Color("HTWGreen"))

            Text("Noch keine Pflanzen gemerkt")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(Color("DarkGreen"))

            Text("Scanne oder suche eine Pflanze und speichere sie über „Auf Wunschliste“ für später.")
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(Color("DarkGreen").opacity(0.64))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity)
        .padding(24)
        .glassBox(cornerRadius: 8)
    }

    private var wishlistCategories: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: "leaf")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(Color("HTWGreen"))

                Text("Kategorien deiner Favoriten")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(Color("DarkGreen"))
            }

            HStack(spacing: 12) {
                WishlistSummaryCard(title: "Gemerkte Pflanzen", icon: "heart.fill", count: wishlistItems.count)
                WishlistSummaryCard(title: "Sammlung", icon: "camera.macro", count: 0)
                WishlistSummaryCard(title: "Später kaufen", icon: "cart", count: wishlistItems.count)
            }
        }
    }

    private var discoverMoreCard: some View {
        Button {
            selectedSection = .all
        } label: {
            HStack(spacing: 16) {
                Circle()
                    .stroke(Color.white.opacity(0.42), style: StrokeStyle(lineWidth: 1.2, dash: [5, 5]))
                    .frame(width: 54, height: 54)
                    .overlay {
                        Image(systemName: "plus")
                            .font(.system(size: 24, weight: .medium))
                            .foregroundColor(.white)
                    }

                VStack(alignment: .leading, spacing: 4) {
                    Text("Weitere Pflanzen entdecken")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundColor(.white)
                    Text("Finde neue Favoriten für deine Wunschliste.")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.white.opacity(0.78))
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer(minLength: 8)

                Image(systemName: "chevron.right")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.white)
            }
            .padding(18)
            .background(
                ZStack(alignment: .trailing) {
                    LinearGradient(
                        colors: [Color("HTWGreen"), Color("DarkGreen")],
                        startPoint: .leading,
                        endPoint: .trailing
                    )

                    Image(systemName: "leaf.fill")
                        .font(.system(size: 120, weight: .bold))
                        .foregroundColor(.white.opacity(0.08))
                        .offset(x: 8, y: -10)
                }
            )
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private var allPlantsPlaceholder: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Alle Pflanzen")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(Color("DarkGreen"))

            Text("Scanne oder suche Pflanzen, um sie auf deine Wunschliste zu setzen.")
                .font(.system(size: 15, weight: .medium))
                .foregroundColor(Color("DarkGreen").opacity(0.64))
                .fixedSize(horizontal: false, vertical: true)
                .padding(18)
                .frame(maxWidth: .infinity, alignment: .leading)
                .glassBox(cornerRadius: 8)
        }
    }

    private var tipsPlaceholder: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Tipps & Tricks")
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(Color("DarkGreen"))

            Text("Hier können später Pflegehinweise, saisonale Tipps und Pflanzenwissen stehen.")
                .font(.system(size: 15, weight: .medium))
                .foregroundColor(Color("DarkGreen").opacity(0.64))
                .fixedSize(horizontal: false, vertical: true)
                .padding(18)
                .frame(maxWidth: .infinity, alignment: .leading)
                .glassBox(cornerRadius: 8)
        }
    }

    private func deleteFromWishlist(_ item: WishlistPlantItem) {
        modelContext.delete(item)
    }

    private func moveToCollection(_ item: WishlistPlantItem) {
        let alreadyInCollection = collectionItems.contains { collectionItem in
            collectionItem.scientificName.caseInsensitiveCompare(item.scientificName) == .orderedSame
        }

        if !alreadyInCollection {
            let collectionItem = CollectionPlantItem(
                plantName: item.plantName,
                scientificName: item.scientificName,
                imageURL: item.imageURL
            )
            modelContext.insert(collectionItem)
        }

        modelContext.delete(item)
    }
}

private enum DiscoverSection: CaseIterable, Identifiable {
    case all
    case wishlist
    case tips

    var id: Self { self }

    var title: String {
        switch self {
        case .all: return "Alle"
        case .wishlist: return "Wunschliste"
        case .tips: return "Tipps & Tricks"
        }
    }
}

private struct WishlistPlantCard: View {
    let item: WishlistPlantItem
    let onDelete: () -> Void
    let onMoveToCollection: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            plantImage
                .frame(maxWidth: .infinity)
                .frame(height: 132)
                .clipped()
                .overlay(alignment: .topTrailing) {
                    Menu {
                        Button {
                            onMoveToCollection()
                        } label: {
                            Label("Zur Sammlung", systemImage: "plus.circle")
                        }

                        Button(role: .destructive) {
                            onDelete()
                        } label: {
                            Label("Von Wunschliste löschen", systemImage: "trash")
                        }
                    } label: {
                        Circle()
                            .fill(Color.white.opacity(0.88))
                            .frame(width: 42, height: 42)
                            .overlay {
                                Image(systemName: "ellipsis")
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundColor(Color("DarkGreen"))
                            }
                            .shadow(color: Color("DarkGreen").opacity(0.08), radius: 8, x: 0, y: 4)
                    }
                    .padding(10)
                }

            VStack(alignment: .leading, spacing: 6) {
                Text(item.plantName)
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(Color("DarkGreen"))
                    .lineLimit(1)
                    .truncationMode(.tail)

                Text(item.scientificName)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(Color("DarkGreen").opacity(0.58))
                    .lineLimit(1)
                    .truncationMode(.tail)

                HStack(spacing: 6) {
                    Image(systemName: "heart.fill")
                        .foregroundColor(.red.opacity(0.72))
                    Text("Wunschliste")
                        .foregroundColor(Color("DarkGreen").opacity(0.62))
                }
                .font(.system(size: 12, weight: .semibold))
                .padding(.top, 2)
            }
            .padding(12)
            .frame(maxWidth: .infinity, minHeight: 92, alignment: .topLeading)
            .background(Color.white.opacity(0.88))
        }
        .background(Color.white.opacity(0.78))
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .shadow(color: Color("DarkGreen").opacity(0.08), radius: 10, x: 0, y: 6)
    }

    @ViewBuilder
    private var plantImage: some View {
        if let imageURL = item.imageURL, let url = URL(string: imageURL) {
            AsyncImage(url: url) { image in
                image
                    .resizable()
                    .scaledToFill()
            } placeholder: {
                PlantArtwork(symbol: "leaf.fill", color: Color("HTWGreen"))
            }
            .clipped()
        } else {
            PlantArtwork(symbol: "leaf.fill", color: Color("HTWGreen"))
        }
    }
}

private struct PlantArtwork: View {
    let symbol: String
    let color: Color

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color.white.opacity(0.26), color.opacity(0.22)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            Circle()
                .fill(color.opacity(0.14))
                .frame(width: 94, height: 94)
                .offset(x: -22, y: 12)

            Image(systemName: symbol)
                .font(.system(size: 62, weight: .semibold))
                .foregroundColor(color.opacity(0.82))
                .shadow(color: Color("DarkGreen").opacity(0.12), radius: 5, x: 0, y: 4)

            ForEach(0..<3) { index in
                Image(systemName: "leaf.fill")
                    .font(.system(size: 28 + CGFloat(index * 5), weight: .bold))
                    .foregroundColor(color.opacity(0.28))
                    .rotationEffect(.degrees(Double(index * 30 - 28)))
                    .offset(x: CGFloat(index * 28 - 34), y: CGFloat(index * 12 - 12))
            }
        }
    }
}

private struct WishlistSummaryCard: View {
    let title: String
    let icon: String
    let count: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 25, weight: .semibold))
                .foregroundColor(Color("HTWGreen"))

            Text(title)
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(Color("DarkGreen"))
                .lineLimit(1)
                .minimumScaleFactor(0.66)

            HStack {
                Spacer()
                Text("\(count)")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Color("HTWGreen"))
                    .clipShape(Capsule())
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassBox(cornerRadius: 8)
    }
}

#Preview {
    JungleView()
        .modelContainer(for: WishlistPlantItem.self, inMemory: true)
}
