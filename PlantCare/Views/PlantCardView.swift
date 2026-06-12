//
//  PlantCardView.swift
//  PlantCare
//
//  Created by Omid Mohammad on 22.05.26.
//

import SwiftData
import SwiftUI

// Plant info card as a navigable view (with back button)
struct PlantCardView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var wishlistItems: [WishlistPlantItem]
    @Query private var collectionItems: [CollectionPlantItem]
    @State private var showWishlistAddedConfirmation: Bool = false
    @State private var showWishlistRemovedConfirmation: Bool = false
    @State private var showCollectionConfirmation: Bool = false

    let plantName: String
    let scientificName: String
    let imageURL: String?
    let description: String
    let wikiURL: String?
    var minLux: Int?
    var maxLux: Int?
    var minTemp: Int?
    var maxTemp: Int?
    var minHumidity: Int?
    var maxHumidity: Int?
    var maxSoilMoist: Int?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Action buttons at the top
                HStack(spacing: 12) {
                    // Add to collection button
                    Button {
                        addToCollection()
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: isInCollection ? "checkmark" : "plus")
                            Text("Zur Sammlung")
                        }
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Color("DarkGreen"))
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .glassEffect(.regular.tint(Color("HTWGreen").opacity(0.3)), in: .capsule)
                    }
                    .disabled(isInCollection)

                    // Wishlist button
                    Button {
                        toggleWishlist()
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: isOnWishlist ? "heart.fill" : "heart")
                            Text(isOnWishlist ? "Von Wunschliste" : "Auf Wunschliste")
                        }
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Color("DarkGreen"))
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .glassEffect(.regular.tint(Color("HTWGreen").opacity(0.3)), in: .capsule)
                    }

                    Spacer()
                }

                // Plant image (full width, fade at bottom)
                ZStack(alignment: .bottom) {
                    if let imageURL = imageURL, let url = URL(string: imageURL) {
                        AsyncImage(url: url) { image in
                            image
                                .resizable()
                                .scaledToFill()
                                .frame(maxWidth: .infinity, maxHeight: 280)
                                .clipped()
                                .mask(
                                    Rectangle()
                                        .fill(Color.black)
                                        .mask(
                                            LinearGradient(
                                                stops: [
                                                    .init(color: .clear, location: 0.0),
                                                    .init(color: .black, location: 0.08),
                                                    .init(color: .black, location: 0.92),
                                                    .init(color: .clear, location: 1.0)
                                                ],
                                                startPoint: .leading,
                                                endPoint: .trailing
                                            )
                                        )
                                        .mask(
                                            LinearGradient(
                                                stops: [
                                                    .init(color: .clear, location: 0.0),
                                                    .init(color: .black, location: 0.08),
                                                    .init(color: .black, location: 0.85),
                                                    .init(color: .clear, location: 1.0)
                                                ],
                                                startPoint: .top,
                                                endPoint: .bottom
                                            )
                                        )
                                )
                        } placeholder: {
                            Rectangle()
                                .fill(Color("HTWGreen").opacity(0.1))
                                .frame(maxWidth: .infinity, maxHeight: 280)
                                .overlay(ProgressView())
                        }
                    } else {
                        Rectangle()
                            .fill(Color("HTWGreen").opacity(0.1))
                            .frame(maxWidth: .infinity, maxHeight: 280)
                            .overlay(
                                Image(systemName: "leaf.fill")
                                    .font(.system(size: 60))
                                    .foregroundColor(Color("HTWGreen").opacity(0.4))
                            )
                    }
                }

                // Plant name + status below image
                VStack(alignment: .leading, spacing: 6) {
                    Text(plantName)
                        .font(.system(size: 26, weight: .bold))
                        .foregroundColor(Color("DarkGreen"))
                    Text(scientificName)
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(Color("DarkGreen").opacity(0.6))
                        .italic()
                    HStack(spacing: 4) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 14))
                            .foregroundColor(Color("HTWGreen"))
                        Text("Erfolgreich erkannt")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(Color("HTWGreen"))
                    }
                    .padding(.top, 2)
                }

                // Care values
                if hasCareValues {
                    Divider()
                    careValuesSection
                }

                Divider()

                // About section
                VStack(alignment: .leading, spacing: 8) {
                    Text("About")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(Color("DarkGreen"))

                    FormattedWikiText(text: description)
                }

                // Wikipedia link
                wikiLink
            }
            .padding(24)
            .padding(.bottom, 40)
        }
        .background(Color("Sand").ignoresSafeArea())
        .navigationTitle(plantName)
        .navigationBarTitleDisplayMode(.inline)
        .alert("Gespeichert", isPresented: $showWishlistAddedConfirmation) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("Die Pflanze wurde deiner Wunschliste hinzugefügt.")
        }
        .alert("Entfernt", isPresented: $showWishlistRemovedConfirmation) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("Die Pflanze wurde aus deiner Wunschliste entfernt.")
        }
        .alert("Hinzugefügt", isPresented: $showCollectionConfirmation) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("Die Pflanze wurde deiner Sammlung hinzugefügt.")
        }
    }

    private var isInCollection: Bool {
        collectionItems.contains { item in
            item.scientificName.caseInsensitiveCompare(scientificName) == .orderedSame
        }
    }

    private var isOnWishlist: Bool {
        wishlistItems.contains { item in
            item.scientificName.caseInsensitiveCompare(scientificName) == .orderedSame
        }
    }

    private func addToCollection() {
        guard !isInCollection else { return }

        let collectionItem = CollectionPlantItem(
            plantName: plantName,
            scientificName: scientificName,
            imageURL: imageURL
        )

        modelContext.insert(collectionItem)
        showCollectionConfirmation = true
    }

    private func toggleWishlist() {
        if let existingItem = wishlistItems.first(where: { item in
            item.scientificName.caseInsensitiveCompare(scientificName) == .orderedSame
        }) {
            modelContext.delete(existingItem)
            showWishlistRemovedConfirmation = true
            return
        }

        let wishlistItem = WishlistPlantItem(
            plantName: plantName,
            scientificName: scientificName,
            imageURL: imageURL,
            plantDescription: description,
            wikiURL: wikiURL
        )

        modelContext.insert(wishlistItem)
        showWishlistAddedConfirmation = true
    }

    // MARK: - Subviews

    @ViewBuilder
    private var plantImage: some View {
        if let imageURL = imageURL, let url = URL(string: imageURL) {
            AsyncImage(url: url) { image in
                image
                    .resizable()
                    .scaledToFill()
                    .frame(maxWidth: .infinity, maxHeight: 280)
                    .clipped()
                    .clipShape(RoundedRectangle(cornerRadius: 16))
            } placeholder: {
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color("Sand").opacity(0.5))
                    .frame(height: 280)
                    .overlay(ProgressView())
            }
        } else {
            RoundedRectangle(cornerRadius: 16)
                .fill(Color("DarkGreen").opacity(0.1))
                .frame(height: 200)
                .overlay(
                    Image(systemName: "leaf.fill")
                        .font(.system(size: 60))
                        .foregroundColor(Color("HTWGreen").opacity(0.4))
                )
        }
    }

    private var careValuesSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Pflege auf einen Blick")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(Color("DarkGreen"))
                .padding(.bottom, 12)

            VStack(spacing: 0) {
                // Difficulty
                careRow(
                    iconName: "leaf.fill",
                    iconColor: Color("HTWGreen"),
                    iconBg: Color("HTWGreen").opacity(0.15),
                    title: "Schwierigkeitsgrad",
                    value: difficultyLabel,
                    valueColor: Color("DarkGreen"),
                    level: difficultyLevel,
                    indicatorType: .bar
                )

                Divider().padding(.leading, 60)

                // Water need
                if maxSoilMoist != nil {
                    careRow(
                        iconName: "drop.fill",
                        iconColor: .blue,
                        iconBg: Color.blue.opacity(0.12),
                        title: "Wasserbedarf",
                        value: wateringLabel(maxSoilMoist: maxSoilMoist!),
                        valueColor: .blue,
                        level: waterLevel,
                        indicatorType: .drop
                    )

                    Divider().padding(.leading, 60)
                }

                // Light need
                if maxLux != nil {
                    careRow(
                        iconName: "sun.max.fill",
                        iconColor: .orange,
                        iconBg: Color.orange.opacity(0.12),
                        title: "Lichtbedarf",
                        value: lightLabel(maxLux: maxLux!),
                        valueColor: .orange,
                        level: lightLevel,
                        indicatorType: .sun
                    )

                    Divider().padding(.leading, 60)
                }

                // Humidity
                if let maxHumidity = maxHumidity {
                    careRow(
                        iconName: "humidity.fill",
                        iconColor: .cyan,
                        iconBg: Color.cyan.opacity(0.12),
                        title: "Feuchtigkeit",
                        value: humidityLabel(maxHumidity: maxHumidity),
                        valueColor: .cyan,
                        level: humidityLevel,
                        indicatorType: .drop
                    )

                    Divider().padding(.leading, 60)
                }

                // Temperature
                if let minTemp = minTemp, let maxTemp = maxTemp {
                    careRow(
                        iconName: "thermometer.medium",
                        iconColor: .red,
                        iconBg: Color.red.opacity(0.12),
                        title: "Temperatur",
                        value: "\(minTemp)–\(maxTemp)°C",
                        valueColor: .red,
                        level: tempLevel,
                        indicatorType: .bar
                    )
                }
            }
            .padding(12)
            .glassBox()
        }
    }

    // Indicator type for the care row
    private enum IndicatorType {
        case bar, drop, sun
    }

    // Single care row matching the design
    private func careRow(iconName: String, iconColor: Color, iconBg: Color, title: String, value: String, valueColor: Color, level: Int, indicatorType: IndicatorType) -> some View {
        HStack(spacing: 12) {
            // Round icon on the left
            Image(systemName: iconName)
                .font(.system(size: 18))
                .foregroundColor(iconColor)
                .frame(width: 40, height: 40)
                .background(iconBg)
                .clipShape(Circle())

            // Title + value
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(Color("DarkGreen"))
                Text(value)
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(valueColor)
            }

            Spacer()

            // 5 level indicators
            HStack(spacing: 4) {
                ForEach(1...5, id: \.self) { i in
                    switch indicatorType {
                    case .bar:
                        RoundedRectangle(cornerRadius: 3)
                            .fill(i <= level ? Color("HTWGreen") : Color("DarkGreen").opacity(0.12))
                            .frame(width: 20, height: 8)
                    case .drop:
                        Image(systemName: "drop.fill")
                            .font(.system(size: 14))
                            .foregroundColor(i <= level ? .blue : Color("DarkGreen").opacity(0.15))
                    case .sun:
                        Image(systemName: "circle.fill")
                            .font(.system(size: 12))
                            .foregroundColor(i <= level ? .orange : Color("DarkGreen").opacity(0.15))
                    }
                }
            }
        }
        .padding(.vertical, 12)
    }

    // MARK: - Level calculations

    private var difficultyLevel: Int {
        // Higher humidity + narrower temp range = harder
        let humidReq = maxHumidity ?? 50
        if humidReq > 70 { return 4 }
        if humidReq > 50 { return 3 }
        if humidReq > 30 { return 2 }
        return 1
    }

    private var difficultyLabel: String {
        switch difficultyLevel {
        case 1: return "Anfänger"
        case 2: return "Einfach"
        case 3: return "Mittel"
        case 4: return "Fortgeschritten"
        default: return "Profi"
        }
    }

    private var waterLevel: Int {
        guard let soil = maxSoilMoist else { return 3 }
        switch soil {
        case 0..<20: return 1
        case 20..<35: return 2
        case 35..<50: return 3
        case 50..<65: return 4
        default: return 5
        }
    }

    private var lightLevel: Int {
        guard let lux = maxLux else { return 3 }
        switch lux {
        case 0..<2500: return 1
        case 2500..<8000: return 2
        case 8000..<15000: return 3
        case 15000..<25000: return 4
        default: return 5
        }
    }

    private var humidityLevel: Int {
        guard let humid = maxHumidity else { return 3 }
        switch humid {
        case 0..<30: return 1
        case 30..<50: return 2
        case 50..<65: return 3
        case 65..<80: return 4
        default: return 5
        }
    }

    private var tempLevel: Int {
        guard let max = maxTemp else { return 3 }
        switch max {
        case 0..<18: return 1
        case 18..<24: return 2
        case 24..<28: return 3
        case 28..<32: return 4
        default: return 5
        }
    }

    private func humidityLabel(maxHumidity: Int) -> String {
        switch maxHumidity {
        case 0..<30: return "Trocken"
        case 30..<50: return "Normal"
        case 50..<70: return "Feucht"
        default: return "Tropisch"
        }
    }

    @ViewBuilder
    private var wikiLink: some View {
        if let wikiURL = wikiURL, let url = URL(string: wikiURL) {
            Link(destination: url) {
                HStack(spacing: 8) {
                    Image(systemName: "link")
                    Text("Auf Wikipedia ansehen")
                }
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(Color("HTWGreen"))
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity)
                .background(Color("HTWGreen").opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 10))
            }
        }
    }

    private var hasCareValues: Bool {
        minLux != nil || minTemp != nil || minHumidity != nil || maxSoilMoist != nil
    }

    // Convert Lux values to human-readable light level
    private func lightLabel(maxLux: Int) -> String {
        switch maxLux {
        case 0..<2500: return "Schatten"
        case 2500..<10000: return "Halbschatten"
        case 10000..<25000: return "Hell"
        default: return "Volle Sonne"
        }
    }

    // Convert soil moisture to watering frequency
    private func wateringLabel(maxSoilMoist: Int) -> String {
        switch maxSoilMoist {
        case 0..<20: return "Alle 10–14 Tage"
        case 20..<40: return "Alle 5–7 Tage"
        case 40..<60: return "Alle 3–5 Tage"
        default: return "Alle 2–3 Tage"
        }
    }

}

#Preview {
    NavigationStack {
        PlantCardView(
            plantName: "Monstera",
            scientificName: "Monstera deliciosa",
            imageURL: nil,
            description: "Die Monstera ist eine tropische Kletterpflanze.",
            wikiURL: "https://en.wikipedia.org/wiki/Monstera_deliciosa",
            minLux: 800,
            maxLux: 15000,
            minTemp: 12,
            maxTemp: 32,
            minHumidity: 30,
            maxHumidity: 85,
            maxSoilMoist: 45
        )
    }
    .modelContainer(for: [WishlistPlantItem.self, CollectionPlantItem.self], inMemory: true)
}
