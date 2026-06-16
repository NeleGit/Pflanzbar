//
//  DiscoverPlantDetailView.swift
//  PlantCare
//

import SwiftData
import SwiftUI

struct DiscoverPlantDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query private var wishlistItems: [WishlistPlantItem]

    let detail: DiscoverPlantDetail

    private var isOnWishlist: Bool {
        wishlistItems.contains { item in
            item.scientificName.caseInsensitiveCompare(detail.scientificName) == .orderedSame
        }
    }

    private var shortDescription: String {
        let intro = detail.description
            .components(separatedBy: "\n")
            .first?
            .trimmingCharacters(in: .whitespacesAndNewlines) ?? detail.description

        guard intro.count > 260 else { return intro }
        return String(intro.prefix(260)) + "..."
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 0) {
                heroSection

                VStack(alignment: .leading, spacing: 20) {
                    summaryCard
                    careOverviewSection
                    growthTipsSection
                    commonProblemsSection
                    reminderCard
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 34)
                .offset(y: -44)
            }
        }
        .background(Color("Sand").ignoresSafeArea())
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
    }

    private var heroSection: some View {
        ZStack(alignment: .top) {
            Color("DarkGreen")
                .frame(height: 92)
                .ignoresSafeArea(edges: .top)

            plantImage
                .frame(height: 290)
                .frame(maxWidth: .infinity)
                .background(Color.white.opacity(0.72))
                .clipShape(
                    UnevenRoundedRectangle(
                        topLeadingRadius: 0,
                        bottomLeadingRadius: 52,
                        bottomTrailingRadius: 0,
                        topTrailingRadius: 0,
                        style: .continuous
                    )
                )

            HStack {
                circleButton(systemImage: "chevron.left", action: { dismiss() })

                Spacer()

                ShareLink(item: detail.wikiURL ?? detail.plantName) {
                    circleIcon(systemImage: "square.and.arrow.up")
                }
                .buttonStyle(.plain)

                Button(action: toggleWishlist) {
                    circleIcon(systemImage: isOnWishlist ? "heart.fill" : "heart")
                        .foregroundColor(isOnWishlist ? Color("HTWGreen") : Color("DarkGreen"))
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 18)
            .padding(.top, 14)
        }
        .frame(height: 318)
    }

    @ViewBuilder
    private var plantImage: some View {
        if let imageURL = detail.imageURL, let url = URL(string: imageURL) {
            AsyncImage(url: url) { phase in
                switch phase {
                case .empty:
                    ProgressView()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .clipped()
                case .failure:
                    plantImagePlaceholder
                @unknown default:
                    plantImagePlaceholder
                }
            }
        } else {
            plantImagePlaceholder
        }
    }

    private var plantImagePlaceholder: some View {
        ZStack {
            Color("HTWGreen").opacity(0.12)
            Image(systemName: "leaf.fill")
                .font(.system(size: 78, weight: .bold))
                .foregroundColor(Color("HTWGreen").opacity(0.42))
        }
    }

    private var summaryCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 4) {
                Text(detail.plantName)
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(Color("DarkGreen"))
                    .lineLimit(2)

                Text(detail.scientificName)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(Color("DarkGreen").opacity(0.62))
                    .lineLimit(1)
            }

            HStack(spacing: 12) {
                quickFact(icon: "sun.max", title: lightTitle, subtitle: lightSubtitle, tint: Color("HTWOrange"))
                quickFact(icon: "drop", title: waterTitle, subtitle: "gießen", tint: .blue.opacity(0.72))
                quickFact(icon: "chart.bar.fill", title: difficultyTitle, subtitle: "Pflegelevel", tint: Color("HTWGreen"))
            }

            Text(shortDescription)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(Color("DarkGreen").opacity(0.72))
                .lineSpacing(3)
                .fixedSize(horizontal: false, vertical: true)

            if let wikiURL = detail.wikiURL, let url = URL(string: wikiURL) {
                Link(destination: url) {
                    HStack(spacing: 5) {
                        Text("Mehr über diese Pflanze")
                        Image(systemName: "chevron.down")
                    }
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(Color("HTWGreen"))
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white.opacity(0.9))
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .shadow(color: Color("DarkGreen").opacity(0.08), radius: 16, x: 0, y: 8)
    }

    private var careOverviewSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Pflegeübersicht")
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(Color("DarkGreen"))

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                careTile(icon: "drop", title: "Gießen", value: wateringDescription)
                careTile(icon: "sun.max", title: "Licht", value: lightDescription)
                careTile(icon: "thermometer.medium", title: "Temperatur", value: temperatureDescription)
                careTile(icon: "humidity", title: "Luftfeuchte", value: humidityDescription)
            }
        }
    }

    private var growthTipsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Tipps für gesundes Wachstum")
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(Color("DarkGreen"))

            VStack(spacing: 0) {
                tipRow(icon: "leaf", title: "Regelmäßig abstauben", text: "Reinige die Blätter alle paar Wochen, damit sie besser atmen können.")
                Divider().padding(.leading, 54)
                tipRow(icon: "shippingbox", title: "Umtopfen", text: "Alle 1–2 Jahre in einen etwas größeren Topf mit frischer Erde setzen.")
                Divider().padding(.leading, 54)
                tipRow(icon: "scissors", title: "Rankhilfe anbieten", text: "Eine Rankhilfe fördert größere Blätter und kräftiges Wachstum.")
            }
            .background(Color.white.opacity(0.78))
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        }
    }

    private var commonProblemsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Häufige Probleme")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(Color("DarkGreen"))

                Spacer()

                Text("Alle anzeigen")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(Color("HTWGreen"))
            }

            HStack(spacing: 10) {
                problemCard(title: "Gelbe Blätter", text: "Meist zu viel Wasser.")
                problemCard(title: "Braune Blattspitzen", text: "Trockene Luft oder Sonne.")
                problemCard(title: "Hängende Blätter", text: "Zu wenig Wasser oder Standort.")
            }
        }
    }

    private var reminderCard: some View {
        HStack(spacing: 12) {
            Image(systemName: "calendar")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(Color("HTWGreen"))
                .frame(width: 38, height: 38)
                .background(Color("HTWGreen").opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

            VStack(alignment: .leading, spacing: 3) {
                Text("Gieß-Erinnerung aktivieren")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(Color("DarkGreen"))
                Text("Erhalte Erinnerungen, um deine Pflanze perfekt zu pflegen.")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(Color("DarkGreen").opacity(0.58))
                    .lineLimit(2)
            }

            Spacer(minLength: 8)

            Button("Aktivieren") { }
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(Color("HTWGreen"))
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .overlay {
                    Capsule()
                        .stroke(Color("HTWGreen").opacity(0.48), lineWidth: 1)
                }
        }
        .padding(12)
        .background(Color("HTWGreen").opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }

    private func quickFact(icon: String, title: String, subtitle: String, tint: Color) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(tint)
                .frame(width: 18)

            VStack(alignment: .leading, spacing: 1) {
                Text(title)
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(Color("DarkGreen"))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                Text(subtitle)
                    .font(.system(size: 9, weight: .medium))
                    .foregroundColor(Color("DarkGreen").opacity(0.58))
                    .lineLimit(1)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func careTile(icon: String, title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(Color("HTWGreen"))

            Text(title)
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(Color("HTWGreen"))

            Text(value)
                .font(.system(size: 10, weight: .medium))
                .foregroundColor(Color("DarkGreen").opacity(0.72))
                .lineLimit(3)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(12)
        .frame(maxWidth: .infinity, minHeight: 116, alignment: .topLeading)
        .background(Color("HTWGreen").opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }

    private func tipRow(icon: String, title: String, text: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(Color("HTWGreen"))
                .frame(width: 34, height: 34)
                .background(Color("HTWGreen").opacity(0.1))
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(Color("DarkGreen"))
                Text(text)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(Color("DarkGreen").opacity(0.62))
                    .lineLimit(2)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(Color("DarkGreen").opacity(0.45))
        }
        .padding(12)
    }

    private func problemCard(title: String, text: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            plantImage
                .frame(height: 44)
                .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))

            Text(title)
                .font(.system(size: 10, weight: .bold))
                .foregroundColor(Color("DarkGreen"))
                .lineLimit(1)
                .minimumScaleFactor(0.75)

            HStack(alignment: .top, spacing: 4) {
                Text(text)
                    .font(.system(size: 9, weight: .medium))
                    .foregroundColor(Color("DarkGreen").opacity(0.62))
                    .lineLimit(2)

                Spacer(minLength: 2)

                Image(systemName: "chevron.right")
                    .font(.system(size: 9, weight: .bold))
                    .foregroundColor(Color("DarkGreen").opacity(0.42))
            }
        }
        .padding(8)
        .frame(maxWidth: .infinity, minHeight: 118, alignment: .topLeading)
        .background(Color.white.opacity(0.78))
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }

    private func circleButton(systemImage: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            circleIcon(systemImage: systemImage)
        }
        .buttonStyle(.plain)
    }

    private func circleIcon(systemImage: String) -> some View {
        Image(systemName: systemImage)
            .font(.system(size: 16, weight: .bold))
            .foregroundColor(Color("DarkGreen"))
            .frame(width: 38, height: 38)
            .background(Color.white.opacity(0.9))
            .clipShape(Circle())
            .shadow(color: Color("DarkGreen").opacity(0.08), radius: 8, x: 0, y: 4)
    }

    private func toggleWishlist() {
        if let existingItem = wishlistItems.first(where: { item in
            item.scientificName.caseInsensitiveCompare(detail.scientificName) == .orderedSame
        }) {
            modelContext.delete(existingItem)
            return
        }

        let wishlistItem = WishlistPlantItem(
            plantName: detail.plantName,
            scientificName: detail.scientificName,
            imageURL: detail.imageURL,
            plantDescription: detail.description,
            wikiURL: detail.wikiURL
        )
        modelContext.insert(wishlistItem)
    }

    private var lightTitle: String {
        guard let maxLux = detail.maxLux else { return "Hell" }
        switch maxLux {
        case 0..<2500: return "Schatten"
        case 2500..<10000: return "Halbschatten"
        default: return "Hell"
        }
    }

    private var lightSubtitle: String {
        guard let maxLux = detail.maxLux else { return "bis halbschattig" }
        return maxLux > 10000 ? "bis halbschattig" : "geeignet"
    }

    private var waterTitle: String {
        guard let soil = detail.maxSoilMoist else { return "Mäßig" }
        switch soil {
        case 0..<25: return "Wenig"
        case 25..<60: return "Mäßig"
        default: return "Häufig"
        }
    }

    private var difficultyTitle: String {
        guard let humidity = detail.maxHumidity else { return "Einfach" }
        return humidity > 70 ? "Mittel" : "Einfach"
    }

    private var wateringDescription: String {
        guard let soil = detail.maxSoilMoist else { return "Wenn die oberen 2–3 cm Erde trocken sind." }
        switch soil {
        case 0..<25: return "Sparsam gießen und Erde antrocknen lassen."
        case 25..<60: return "Wenn die oberen 2–3 cm Erde trocken sind."
        default: return "Regelmäßig feucht halten, Staunässe vermeiden."
        }
    }

    private var lightDescription: String {
        guard let maxLux = detail.maxLux else { return "Heller Standort, indirektes Licht bevorzugt." }
        switch maxLux {
        case 0..<2500: return "Schattiger bis halbschattiger Standort."
        case 2500..<10000: return "Heller Standort mit indirektem Licht."
        default: return "Sehr heller Standort, direkte Mittagssonne vermeiden."
        }
    }

    private var temperatureDescription: String {
        if let minTemp = detail.minTemp, let maxTemp = detail.maxTemp {
            return "Ideal sind \(minTemp)–\(maxTemp) °C für gesundes Wachstum."
        }
        return "Warme Raumtemperatur ist meist ideal."
    }

    private var humidityDescription: String {
        guard let humidity = detail.maxHumidity else { return "Normale bis leicht erhöhte Luftfeuchtigkeit." }
        return humidity > 70 ? "Hohe Luftfeuchtigkeit bevorzugt." : "Normale Raumluft ist ausreichend."
    }
}

#Preview {
    NavigationStack {
        DiscoverPlantDetailView(
            detail: DiscoverPlantDetail(
                plantName: "Monstera deliciosa",
                scientificName: "Monstera deliciosa",
                imageURL: nil,
                description: "Die Monstera deliciosa ist eine beliebte Zimmerpflanze, bekannt für ihre großen, dekorativen Blätter mit charakteristischen Einschnitten. Sie ist pflegeleicht und wächst schnell.",
                wikiURL: "https://en.wikipedia.org/wiki/Monstera_deliciosa",
                minLux: 800,
                maxLux: 15000,
                minTemp: 18,
                maxTemp: 27,
                minHumidity: 40,
                maxHumidity: 75,
                maxSoilMoist: 45
            )
        )
    }
    .modelContainer(for: [WishlistPlantItem.self, CollectionPlantItem.self], inMemory: true)
}
