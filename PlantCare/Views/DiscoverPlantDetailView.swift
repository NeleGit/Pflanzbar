//
//  DiscoverPlantDetailView.swift
//  PlantCare
//

import SwiftData
import SwiftUI

struct DiscoverPlantDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Environment(\.colorScheme) private var colorScheme
    @Query private var wishlistItems: [WishlistPlantItem]
    @State private var isDescriptionExpanded = false

    let detail: DiscoverPlantDetail

    private struct GrowthTip: Identifiable {
        let id: String
        let icon: String
        let title: String
        let text: String
    }

    private struct PlantProblem: Identifiable {
        let id: String
        let title: String
        let text: String
    }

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

    private var cardBackground: Color {
        colorScheme == .dark ? Color(red: 0.13, green: 0.18, blue: 0.16) : .white.opacity(0.9)
    }

    private var secondaryCardBackground: Color {
        colorScheme == .dark ? Color(red: 0.15, green: 0.22, blue: 0.18) : .white.opacity(0.78)
    }

    private var tintedCardBackground: Color {
        colorScheme == .dark ? Color("HTWGreen").opacity(0.16) : Color("HTWGreen").opacity(0.08)
    }

    private var primaryTextColor: Color {
        colorScheme == .dark ? .white.opacity(0.92) : Color("DarkGreen")
    }

    private var secondaryTextColor: Color {
        colorScheme == .dark ? .white.opacity(0.64) : Color("DarkGreen").opacity(0.62)
    }

    private var bodyTextColor: Color {
        colorScheme == .dark ? .white.opacity(0.70) : Color("DarkGreen").opacity(0.72)
    }

    private var controlBackground: Color {
        colorScheme == .dark ? Color(red: 0.13, green: 0.18, blue: 0.16) : .white.opacity(0.9)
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
        .background(BackgroundView())
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
        .simultaneousGesture(
            DragGesture(minimumDistance: 30)
                .onEnded { value in
                    guard value.translation.width > 80,
                          abs(value.translation.height) < 60 else { return }
                    dismiss()
                }
        )
    }

    private var heroSection: some View {
        ZStack(alignment: .top) {
            (colorScheme == .dark ? Color(red: 0.05, green: 0.11, blue: 0.09) : Color("DarkGreen"))
                .frame(height: 92)
                .ignoresSafeArea(edges: .top)

            plantImage
                .frame(height: 290)
                .frame(maxWidth: .infinity)
                .background(colorScheme == .dark ? Color(red: 0.13, green: 0.18, blue: 0.16) : .white.opacity(0.72))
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
                        .foregroundColor(isOnWishlist ? Color("HTWGreen") : primaryTextColor)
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
                    .foregroundColor(primaryTextColor)
                    .lineLimit(2)

                Text(detail.scientificName)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(secondaryTextColor)
                    .lineLimit(1)
            }

            HStack(spacing: 12) {
                quickFact(icon: "sun.max", title: lightTitle, subtitle: lightSubtitle, tint: Color("HTWOrange"))
                quickFact(icon: "drop", title: waterTitle, subtitle: "gießen", tint: .blue.opacity(0.72))
                quickFact(icon: "chart.bar.fill", title: difficultyTitle, subtitle: "Pflegelevel", tint: Color("HTWGreen"))
            }

            Text(isDescriptionExpanded ? detail.description : shortDescription)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(bodyTextColor)
                .lineSpacing(3)
                .fixedSize(horizontal: false, vertical: true)

            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    isDescriptionExpanded.toggle()
                }
            } label: {
                HStack(spacing: 5) {
                    Text(isDescriptionExpanded ? "Weniger anzeigen" : "Mehr über diese Pflanze")
                    Image(systemName: isDescriptionExpanded ? "chevron.up" : "chevron.down")
                }
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(Color("HTWGreen"))
            }
            .buttonStyle(.plain)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .shadow(color: Color("DarkGreen").opacity(0.08), radius: 16, x: 0, y: 8)
    }

    private var careOverviewSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Pflegeübersicht")
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(primaryTextColor)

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
                .foregroundColor(primaryTextColor)

            VStack(spacing: 0) {
                ForEach(Array(growthTips.enumerated()), id: \.element.id) { index, tip in
                    tipRow(icon: tip.icon, title: tip.title, text: tip.text)

                    if index < growthTips.count - 1 {
                        Divider().padding(.leading, 54)
                    }
                }
            }
            .background(secondaryCardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        }
    }

    private var commonProblemsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Häufige Probleme")
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(primaryTextColor)

            HStack(spacing: 10) {
                ForEach(commonProblems) { problem in
                    problemCard(title: problem.title, text: problem.text)
                }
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
                    .foregroundColor(primaryTextColor)
                Text("Erhalte Erinnerungen, um deine Pflanze perfekt zu pflegen.")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(secondaryTextColor)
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
        .background(tintedCardBackground)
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
                    .foregroundColor(primaryTextColor)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                Text(subtitle)
                    .font(.system(size: 9, weight: .medium))
                    .foregroundColor(secondaryTextColor)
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
                .foregroundColor(bodyTextColor)
                .lineLimit(3)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(12)
        .frame(maxWidth: .infinity, minHeight: 116, alignment: .topLeading)
        .background(tintedCardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }

    private func tipRow(icon: String, title: String, text: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(Color("HTWGreen"))
                .frame(width: 34, height: 34)
                .background(tintedCardBackground)
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(primaryTextColor)
                Text(text)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(secondaryTextColor)
                    .lineLimit(2)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(secondaryTextColor)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func problemCard(title: String, text: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.system(size: 10, weight: .bold))
                .foregroundColor(primaryTextColor)
                .lineLimit(1)
                .minimumScaleFactor(0.75)

            Text(text)
                .font(.system(size: 9, weight: .medium))
                .foregroundColor(secondaryTextColor)
                .lineLimit(4)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(8)
        .frame(maxWidth: .infinity, minHeight: 132, alignment: .topLeading)
        .background(secondaryCardBackground)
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
            .foregroundColor(primaryTextColor)
            .frame(width: 38, height: 38)
            .background(cardBackground)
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

    private var normalizedPlantName: String {
        "\(detail.plantName) \(detail.scientificName)".lowercased()
    }

    private var commonProblems: [PlantProblem] {
        var problems: [PlantProblem] = []
        let name = normalizedPlantName

        if let soil = detail.maxSoilMoist {
            if soil < 25 {
                problems.append(PlantProblem(id: "mushy-roots", title: "Weiche Wurzeln", text: "Oft durch zu häufiges Gießen."))
                problems.append(PlantProblem(id: "yellow-leaves-dry", title: "Gelbe Blätter", text: "Kann bei Staunässe auftreten."))
            } else if soil > 60 {
                problems.append(PlantProblem(id: "dry-edges", title: "Trockene Ränder", text: "Erde trocknet zu stark aus."))
                problems.append(PlantProblem(id: "drooping", title: "Hängende Blätter", text: "Meist Wassermangel."))
            } else {
                problems.append(PlantProblem(id: "yellow-leaves", title: "Gelbe Blätter", text: "Oft zu viel Wasser."))
            }
        } else {
            problems.append(PlantProblem(id: "watering", title: "Gießfehler", text: "Erde vor dem Gießen prüfen."))
        }

        if let maxLux = detail.maxLux {
            if maxLux < 2500 {
                problems.append(PlantProblem(id: "pale-leaves", title: "Blasse Blätter", text: "Standort eventuell zu hell."))
            } else if maxLux > 15000 {
                problems.append(PlantProblem(id: "sunburn", title: "Verbrannte Flecken", text: "Direkte Sonne langsam angewöhnen."))
            } else {
                problems.append(PlantProblem(id: "leggy-growth", title: "Langer Wuchs", text: "Meist zu wenig Licht."))
            }
        }

        if let humidity = detail.maxHumidity, humidity > 70 {
            problems.append(PlantProblem(id: "brown-tips", title: "Braune Spitzen", text: "Oft zu trockene Luft."))
        }

        if name.contains("calathea") || name.contains("maranta") || name.contains("fittonia") {
            problems.append(PlantProblem(id: "crispy-leaves", title: "Eingerollte Blätter", text: "Luft zu trocken oder Wasser zu kalkhaltig."))
        } else if name.contains("ficus") {
            problems.append(PlantProblem(id: "leaf-drop", title: "Blattverlust", text: "Häufig nach Standortwechsel."))
        } else if name.contains("alocasia") {
            problems.append(PlantProblem(id: "spots", title: "Blattflecken", text: "Staunässe oder kalter Standort."))
        } else if name.contains("monstera") || name.contains("philodendron") || name.contains("epipremnum") {
            problems.append(PlantProblem(id: "small-leaves", title: "Kleine Blätter", text: "Mehr Licht oder Rankhilfe nötig."))
        } else if name.contains("aloe") || name.contains("crassula") || name.contains("sansevieria") || name.contains("zamioculcas") {
            problems.append(PlantProblem(id: "soft-leaves", title: "Weiche Blätter", text: "Meist ein Zeichen für zu viel Wasser."))
        }

        problems.append(PlantProblem(id: "pests", title: "Kleine Schädlinge", text: "Blattunterseiten regelmäßig prüfen."))

        return Array(problems.prefix(3))
    }

    private var growthTips: [GrowthTip] {
        var tips: [GrowthTip] = []
        let normalizedName = normalizedPlantName

        if let soil = detail.maxSoilMoist {
            if soil < 25 {
                tips.append(GrowthTip(id: "dry-soil", icon: "drop", title: "Erde gut antrocknen lassen", text: "Diese Pflanze verträgt zu nasse Erde schlecht. Gieße erst, wenn der Topf deutlich leichter wirkt."))
            } else if soil > 60 {
                tips.append(GrowthTip(id: "moist-soil", icon: "drop.fill", title: "Gleichmäßig feucht halten", text: "Halte das Substrat leicht feucht, vermeide aber stehendes Wasser im Übertopf."))
            } else {
                tips.append(GrowthTip(id: "moderate-soil", icon: "drop", title: "Mäßig gießen", text: "Prüfe die oberen 2–3 cm Erde. Sind sie trocken, ist ein guter Zeitpunkt zum Gießen."))
            }
        } else {
            tips.append(GrowthTip(id: "check-soil", icon: "drop", title: "Erde vor dem Gießen prüfen", text: "Taste die oberste Erdschicht ab, statt nach festem Kalender zu gießen."))
        }

        if let maxLux = detail.maxLux {
            if maxLux < 2500 {
                tips.append(GrowthTip(id: "shade-light", icon: "sun.min", title: "Vor direkter Sonne schützen", text: "Ein heller Schattenplatz ist besser als direkte Mittagssonne."))
            } else if maxLux > 15000 {
                tips.append(GrowthTip(id: "bright-light", icon: "sun.max", title: "Sehr hell stellen", text: "Wähle einen hellen Platz am Fenster und gewöhne die Pflanze langsam an mehr Licht."))
            } else {
                tips.append(GrowthTip(id: "indirect-light", icon: "sun.max", title: "Indirektes Licht bevorzugen", text: "Ein heller Standort ohne starke Mittagssonne unterstützt gleichmäßiges Wachstum."))
            }
        }

        if let humidity = detail.maxHumidity, humidity > 70 {
            tips.append(GrowthTip(id: "humidity", icon: "humidity", title: "Luftfeuchte erhöhen", text: "Stelle die Pflanze nicht direkt an die Heizung und gruppiere sie mit anderen Pflanzen."))
        }

        if let minTemp = detail.minTemp, minTemp >= 18 {
            tips.append(GrowthTip(id: "warm-place", icon: "thermometer.medium", title: "Warm und zugfrei halten", text: "Vermeide kalte Fensterbänke und starke Temperaturschwankungen."))
        }

        if normalizedName.contains("monstera") || normalizedName.contains("epipremnum") || normalizedName.contains("philodendron") {
            tips.append(GrowthTip(id: "climbing-support", icon: "arrow.up.right", title: "Rankhilfe anbieten", text: "Eine Rankhilfe unterstützt größere Blätter und einen stabileren Wuchs."))
        } else if normalizedName.contains("ficus") {
            tips.append(GrowthTip(id: "stable-place", icon: "location", title: "Standort selten wechseln", text: "Ficus-Arten reagieren oft empfindlich auf häufige Standortwechsel."))
        } else if normalizedName.contains("calathea") || normalizedName.contains("maranta") {
            tips.append(GrowthTip(id: "soft-water", icon: "drop.degreesign", title: "Weiches Wasser nutzen", text: "Kalkarmes Wasser hilft, braune Blattspitzen zu vermeiden."))
        } else {
            tips.append(GrowthTip(id: "clean-leaves", icon: "leaf", title: "Blätter regelmäßig kontrollieren", text: "Entferne Staub und prüfe die Blattunterseiten gelegentlich auf Schädlinge."))
        }

        return Array(tips.prefix(3))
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
