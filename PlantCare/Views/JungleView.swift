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
    @EnvironmentObject private var plantStorage: PlantStorageService
    @Query(sort: \WishlistPlantItem.addedAt, order: .reverse) private var wishlistItems: [WishlistPlantItem]

    @State private var selectedSection: DiscoverSection = .all
    @State private var searchText: String = ""
    @State private var showsAllRecommendedPlants: Bool = false
    @State private var selectedCategoryTitle: String?
    @State private var selectedTipTopic: String = "Alle Themen"
    @State private var selectedTipFilter: TipFilterSelection?
    @State private var showsPlantQuiz = false
    @State private var showsMythTips: Bool = false
    @State private var selectedTipArticle: DiscoverTip?
    @State private var selectedPlantDetail: DiscoverPlantDetail?
    @State private var wishlistItemForCollection: WishlistPlantItem?
    @State private var showsWishlistAddPlant: Bool = false
    @State private var isLoadingPlantDetail: Bool = false
    @State private var showPlantDetailError: Bool = false
    @State private var plantDetailErrorMessage: String = ""
    @State private var recommendedPlantImageURLs: [String: String] = [:]
    @State private var loadingRecommendedPlantImageNames: Set<String> = []

    private let plantbookService = OpenPlantbookService()
    private let wikipediaService = WikipediaService()
    private let recommendedPlants = DiscoverPlant.samplePlants
    private let discoverCategories = DiscoverCategory.sampleCategories
    private let discoverTips = DiscoverTip.sampleTips

    private var filteredRecommendedPlants: [DiscoverPlant] {
        let trimmedSearch = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedSearch.isEmpty else { return recommendedPlants }

        return recommendedPlants.filter { plant in
            plant.name.localizedCaseInsensitiveContains(trimmedSearch)
                || plant.scientificName.localizedCaseInsensitiveContains(trimmedSearch)
                || plant.subtitle.localizedCaseInsensitiveContains(trimmedSearch)
        }
    }

    private var filteredWishlistItems: [WishlistPlantItem] {
        let trimmedSearch = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedSearch.isEmpty else { return wishlistItems }

        return wishlistItems.filter { item in
            item.plantName.localizedCaseInsensitiveContains(trimmedSearch)
                || item.scientificName.localizedCaseInsensitiveContains(trimmedSearch)
        }
    }

    var body: some View {
        NavigationStack {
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
            .navigationDestination(item: $selectedPlantDetail) { detail in
                DiscoverPlantDetailView(detail: detail)
            }
            .navigationDestination(item: $selectedTipArticle) { tip in
                TipArticleDetailView(tip: tip) {
                    selectedTipArticle = nil
                }
            }
            .navigationDestination(item: $selectedTipFilter) { filter in
                TipFilterDetailView(title: filter.title, tips: tips(for: filter.title))
            }
            .navigationDestination(isPresented: $showsMythTips) {
                MythTipsDetailView()
            }
            .navigationDestination(isPresented: $showsWishlistAddPlant) {
                if let item = wishlistItemForCollection {
                    AddPlantView(
                        plantName: item.plantName,
                        scientificName: item.scientificName,
                        imageURL: item.imageURL ?? recommendedPlantImageURLs[item.scientificName],
                        storage: plantStorage,
                        dismissAfterSave: true,
                        onSaveComplete: {
                            modelContext.delete(item)
                            selectedSection = .wishlist
                        }
                    )
                }
            }
            .onChange(of: showsWishlistAddPlant) { _, isPresented in
                if !isPresented {
                    wishlistItemForCollection = nil
                }
            }
            .navigationDestination(isPresented: $showsPlantQuiz) {
                PlantQuizView()
            }
            .overlay {
                if isLoadingPlantDetail {
                    loadingPlantDetailOverlay
                }
            }
            .alert("Pflanze konnte nicht geladen werden", isPresented: $showPlantDetailError) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(plantDetailErrorMessage)
            }
        }
    }

    private var loadingPlantDetailOverlay: some View {
        ZStack {
            Color.black.opacity(0.18)
                .ignoresSafeArea()

            VStack(spacing: 12) {
                ProgressView()
                    .tint(Color("HTWGreen"))

                Text("Pflanze wird geladen...")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(Color("DarkGreen"))
            }
            .padding(22)
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            .shadow(color: Color("DarkGreen").opacity(0.16), radius: 18, x: 0, y: 10)
        }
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
                    .background(.ultraThinMaterial)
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
                        showsAllRecommendedPlants = false
                        selectedCategoryTitle = nil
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

    private var searchPlaceholder: String {
        switch selectedSection {
        case .all: return "Pflanzen suchen..."
        case .wishlist: return "Wunschliste durchsuchen..."
        case .tips: return "Tipps durchsuchen..."
        }
    }

    private var searchField: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 17, weight: .medium))
                .foregroundColor(Color("DarkGreen").opacity(0.45))

            TextField(searchPlaceholder, text: $searchText)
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
                            onOpenDetail: { loadWishlistPlantDetail(for: item) },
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
                WishlistSummaryCard(title: "Wunschliste", icon: "heart.fill", count: wishlistItems.count)
                WishlistSummaryCard(title: "Sammlung", icon: "camera.macro", count: plantStorage.plants.count)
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
        Group {
            if let selectedCategoryTitle {
                categoryPlantsGrid(title: selectedCategoryTitle)
            } else if showsAllRecommendedPlants {
                allRecommendedPlantsGrid
            } else {
                VStack(alignment: .leading, spacing: 22) {
                    searchField

                    discoverSectionHeader(title: "Für dich empfohlen", actionTitle: "Alle anzeigen") {
                        showsAllRecommendedPlants = true
                    }

                    ScrollView(.horizontal, showsIndicators: false) {
                        LazyHStack(spacing: 14) {
                            ForEach(filteredRecommendedPlants) { plant in
                                recommendedPlantCard(for: plant, width: 166)
                            }
                        }
                        .padding(.vertical, 2)
                    }
                    .padding(.trailing, -20)

                    VStack(alignment: .leading, spacing: 12) {
                        Text("Beliebte Kategorien")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(Color("DarkGreen"))

                        HStack(spacing: 10) {
                            ForEach(discoverCategories) { category in
                                Button {
                                    selectedCategoryTitle = category.title
                                    showsAllRecommendedPlants = false
                                } label: {
                                    DiscoverCategoryCard(category: category)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        discoverSectionHeader(title: "Tipps & Tricks", actionTitle: "Alle anzeigen") {
                            selectedSection = .tips
                        }

                        ScrollView(.horizontal, showsIndicators: false) {
                            LazyHStack(spacing: 12) {
                                ForEach(discoverTips.prefix(4)) { tip in
                                    Button {
                                        selectedTipArticle = tip
                                    } label: {
                                        DiscoverTipCard(tip: tip)
                                            .frame(width: 250)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(.vertical, 2)
                        }
                        .padding(.trailing, -20)
                    }
                }
            }
        }
        .task {
            await preloadVisibleRecommendedPlantImages()
        }
    }

    private var allRecommendedPlantsGrid: some View {
        plantGrid(title: "Alle Pflanzen", subtitle: "Entdecke alle empfohlenen Pflanzen.", plants: recommendedPlants) {
            showsAllRecommendedPlants = false
        }
    }

    private func categoryPlantsGrid(title: String) -> some View {
        plantGrid(title: title, subtitle: categoryDescription(for: title), plants: plants(for: title)) {
            selectedCategoryTitle = nil
        }
    }

    private func plantGrid(title: String, subtitle: String, plants: [DiscoverPlant], onBack: @escaping () -> Void) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 10) {
                Button(action: onBack) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(Color("DarkGreen"))
                        .frame(width: 34, height: 34)
                        .background(.ultraThinMaterial)
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Zurück zur Übersicht")

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(Color("DarkGreen"))

                    Text("\(plants.count) Pflanzen")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(Color("DarkGreen").opacity(0.62))
                }

                Spacer()
            }

            Text(subtitle)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(Color("DarkGreen").opacity(0.68))
                .fixedSize(horizontal: false, vertical: true)

            LazyVGrid(columns: [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)], spacing: 16) {
                ForEach(plants) { plant in
                    recommendedPlantCard(for: plant)
                }
            }

        }
        .simultaneousGesture(
            DragGesture(minimumDistance: 30)
                .onEnded { value in
                    guard value.translation.width > 80,
                          abs(value.translation.height) < 60 else { return }
                    onBack()
                }
        )
    }

    private func plants(for categoryTitle: String) -> [DiscoverPlant] {
        switch categoryTitle {
        case "Hängepflanzen":
            return recommendedPlants.filter { plant in
                let name = plant.searchKey
                return name.contains("epipremnum")
                    || name.contains("philodendron")
                    || name.contains("hedera")
                    || name.contains("hoya")
                    || name.contains("tradescantia")
                    || name.contains("ceropegia")
                    || name.contains("aeschynanthus")
                    || name.contains("chlorophytum")
            }
        case "Sukkulenten":
            return recommendedPlants.filter { plant in
                let name = plant.searchKey
                return name.contains("aloe")
                    || name.contains("crassula")
                    || name.contains("sansevieria")
                    || name.contains("zamioculcas")
                    || name.contains("peperomia")
                    || name.contains("hoya")
                    || name.contains("ceropegia")
                    || name.contains("yucca")
            }
        case "Pflegeleicht":
            return recommendedPlants.filter { plant in
                let name = plant.searchKey
                return name.contains("monstera")
                    || name.contains("epipremnum")
                    || name.contains("zamioculcas")
                    || name.contains("sansevieria")
                    || name.contains("peperomia")
                    || name.contains("chlorophytum")
                    || name.contains("dracaena")
                    || name.contains("schefflera")
                    || name.contains("aglaonema")
                    || name.contains("yucca")
                    || name.contains("aloe")
                    || name.contains("crassula")
            }
        default:
            return recommendedPlants
        }
    }

    private func categoryDescription(for categoryTitle: String) -> String {
        switch categoryTitle {
        case "Hängepflanzen":
            return "Rankende und hängende Pflanzen für Regale, Ampeln und hohe Plätze."
        case "Sukkulenten":
            return "Robuste Wasserspeicher für helle Standorte und zurückhaltendes Gießen."
        case "Pflegeleicht":
            return "Unkomplizierte Pflanzen, die kleine Pflegefehler eher verzeihen."
        default:
            return "Grüne Begleiter für dein Zuhause. Entdecke pflegeleichte Klassiker und besondere Schätze."
        }
    }


    private func recommendedPlantCard(for plant: DiscoverPlant, width: CGFloat? = nil) -> some View {
        DiscoverPlantCard(
            plant: plant,
            imageURL: recommendedPlantImageURLs[plant.scientificName],
            cardWidth: width,
            isOnWishlist: isRecommendedPlantOnWishlist(plant),
            onToggleWishlist: { toggleRecommendedPlantWishlist(plant) },
            onOpenDetail: { loadDiscoverPlantDetail(for: plant) },
            onLoadPreviewImage: { await loadRecommendedPlantImage(for: plant) }
        )
    }

    private func discoverSectionHeader(title: String, actionTitle: String, action: @escaping () -> Void = { }) -> some View {
        HStack {
            Text(title)
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(Color("DarkGreen"))

            Spacer()

            Button(actionTitle, action: action)
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(Color("HTWGreen"))
        }
    }

    private func isRecommendedPlantOnWishlist(_ plant: DiscoverPlant) -> Bool {
        wishlistItems.contains { item in
            item.scientificName.caseInsensitiveCompare(plant.scientificName) == .orderedSame
        }
    }

    private func toggleRecommendedPlantWishlist(_ plant: DiscoverPlant) {
        if let existingItem = wishlistItems.first(where: { item in
            item.scientificName.caseInsensitiveCompare(plant.scientificName) == .orderedSame
        }) {
            modelContext.delete(existingItem)
            return
        }

        let wishlistItem = WishlistPlantItem(
            plantName: plant.name,
            scientificName: plant.scientificName,
            imageURL: recommendedPlantImageURLs[plant.scientificName],
            plantDescription: plant.description,
            wikiURL: nil
        )
        modelContext.insert(wishlistItem)
    }

    private func preloadVisibleRecommendedPlantImages() async {
        await withTaskGroup(of: Void.self) { group in
            for plant in filteredRecommendedPlants.prefix(8) {
                group.addTask {
                    await loadRecommendedPlantImage(for: plant)
                }
            }
        }
    }

    private func loadRecommendedPlantImage(for plant: DiscoverPlant) async {
        let shouldLoad = await MainActor.run {
            guard recommendedPlantImageURLs[plant.scientificName] == nil,
                  !loadingRecommendedPlantImageNames.contains(plant.scientificName) else {
                return false
            }

            loadingRecommendedPlantImageNames.insert(plant.scientificName)
            return true
        }

        guard shouldLoad else { return }

        var imageURL: String?

        if let plantbookResult = (try? await plantbookService.search(query: plant.scientificName))?.first,
           let careDetail = try? await plantbookService.getDetail(pid: plantbookResult.pid) {
            imageURL = careDetail.imageURL
        }

        if imageURL == nil,
           let wikiResult = (try? await wikipediaService.search(query: plant.scientificName))?.first,
           let wikiDetail = try? await wikipediaService.getDetail(pageId: wikiResult.pageId) {
            imageURL = wikiDetail.imageURL
        }

        await MainActor.run {
            if let imageURL {
                recommendedPlantImageURLs[plant.scientificName] = imageURL
            }

            loadingRecommendedPlantImageNames.remove(plant.scientificName)
        }
    }

    private func loadDiscoverPlantDetail(for plant: DiscoverPlant) {
        loadPlantDetail(
            plantName: plant.name,
            scientificName: plant.scientificName,
            imageURL: nil,
            description: plant.description,
            wikiURL: nil
        )
    }

    private func loadWishlistPlantDetail(for item: WishlistPlantItem) {
        loadPlantDetail(
            plantName: item.plantName,
            scientificName: item.scientificName,
            imageURL: item.imageURL,
            description: item.plantDescription,
            wikiURL: item.wikiURL
        )
    }

    private func loadPlantDetail(
        plantName: String,
        scientificName: String,
        imageURL: String?,
        description: String,
        wikiURL: String?
    ) {
        guard !isLoadingPlantDetail else { return }

        isLoadingPlantDetail = true

        Task {
            var detail = DiscoverPlantDetail(
                plantName: plantName,
                scientificName: scientificName,
                imageURL: imageURL,
                description: description,
                wikiURL: wikiURL,
                minLux: nil,
                maxLux: nil,
                minTemp: nil,
                maxTemp: nil,
                minHumidity: nil,
                maxHumidity: nil,
                maxSoilMoist: nil
            )

            do {
                if let plantbookResult = (try await plantbookService.search(query: scientificName)).first {
                    let careDetail = try await plantbookService.getDetail(pid: plantbookResult.pid)
                    detail = detail.withPlantbookData(
                        plantName: plantbookResult.displayName.isEmpty ? plantName : plantbookResult.displayName,
                        scientificName: plantbookResult.pid.isEmpty ? scientificName : plantbookResult.pid,
                        imageURL: careDetail.imageURL ?? imageURL,
                        minLux: careDetail.minLux,
                        maxLux: careDetail.maxLux,
                        minTemp: careDetail.minTemp,
                        maxTemp: careDetail.maxTemp,
                        minHumidity: careDetail.minHumid,
                        maxHumidity: careDetail.maxHumid,
                        maxSoilMoist: careDetail.maxSoil
                    )
                }

                if let wikiResult = (try await wikipediaService.search(query: detail.scientificName)).first {
                    let wikiDetail = try await wikipediaService.getDetail(pageId: wikiResult.pageId)
                    detail = detail.withWikipediaData(
                        description: wikiDetail.extract.isEmpty ? description : wikiDetail.extract,
                        imageURL: detail.imageURL ?? wikiDetail.imageURL,
                        wikiURL: "https://en.wikipedia.org/?curid=\(wikiResult.pageId)"
                    )
                }

                await MainActor.run {
                    selectedPlantDetail = detail
                    isLoadingPlantDetail = false
                }
            } catch {
                await MainActor.run {
                    plantDetailErrorMessage = "Bitte prüfe deine Internetverbindung und versuche es erneut."
                    showPlantDetailError = true
                    isLoadingPlantDetail = false
                }
            }
        }
    }

    private var tipsPlaceholder: some View {
        VStack(alignment: .leading, spacing: 22) {
            tipTopicChips
            recommendedTipSection
            tipCategorySection
            quizEntrySection
            allTipsSection
        }
    }

    private var tipTopicChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(tipTopics, id: \.self) { topic in
                    Button {
                        selectedTipTopic = topic
                        selectedTipFilter = TipFilterSelection(title: topic)
                    } label: {
                        HStack(spacing: 6) {
                            if let icon = tipTopicIcon(for: topic) {
                                Image(systemName: icon)
                            }
                            Text(topic)
                        }
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(topic == "Alle Themen" ? .white : Color("DarkGreen").opacity(0.72))
                        .padding(.horizontal, 14)
                        .padding(.vertical, 9)
                        .background(topic == "Alle Themen" ? Color("HTWGreen") : Color("DarkGreen").opacity(0.08))
                        .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)

                    if topic == "Alle Themen" {
                        quizTopicChip
                    }
                }
            }
            .padding(.vertical, 2)
        }
        .padding(.trailing, -20)
    }

    private var quizTopicChip: some View {
        Button {
            showsPlantQuiz = true
        } label: {
            HStack(spacing: 6) {
                Image(systemName: "questionmark.circle")
                Text("Quiz")
            }
            .font(.system(size: 13, weight: .bold))
            .foregroundColor(Color("DarkGreen").opacity(0.72))
            .padding(.horizontal, 14)
            .padding(.vertical, 9)
            .background(.ultraThinMaterial)
            .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }

    private var recommendedTipSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Empfohlener Tipp")
                .font(.system(size: 19, weight: .bold))
                .foregroundColor(Color("DarkGreen"))

            if let tip = filteredTips.first {
                Button {
                    selectedTipArticle = tip
                } label: {
                    FeaturedTipCard(tip: tip)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var tipCategorySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Entdecke nach Thema")
                .font(.system(size: 19, weight: .bold))
                .foregroundColor(Color("DarkGreen"))

            LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                ForEach(DiscoverTipCategory.sampleCategories) { category in
                    Button {
                        if category.title == "Mythos oder Wahrheit" {
                            showsMythTips = true
                        } else {
                            selectedTipTopic = category.filterTopic
                            selectedTipFilter = TipFilterSelection(title: category.filterTopic)
                        }
                    } label: {
                        TipCategoryCard(category: category)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var quizEntrySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Teste dein Wissen")
                .font(.system(size: 19, weight: .bold))
                .foregroundColor(Color("DarkGreen"))

            Button {
                showsPlantQuiz = true
            } label: {
                HStack(spacing: 14) {
                    Image(systemName: "questionmark.circle")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(.white)
                        .frame(width: 42, height: 42)
                        .background(Color.white.opacity(0.18))
                        .clipShape(Circle())

                    VStack(alignment: .leading, spacing: 3) {
                        Text("Pflanzen-Quiz")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.white)

                        Text("3 Fragen - in 1 Minute schlauer")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(.white.opacity(0.78))
                    }

                    Spacer()

                    Image(systemName: "chevron.right")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.white.opacity(0.9))
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color("HTWGreen"))
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                .shadow(color: Color("DarkGreen").opacity(0.12), radius: 12, x: 0, y: 6)
            }
            .buttonStyle(.plain)
        }
    }

    private var allTipsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Alle Tipps")
                .font(.system(size: 19, weight: .bold))
                .foregroundColor(Color("DarkGreen"))

            VStack(spacing: 12) {
                ForEach(discoverTips) { tip in
                    Button {
                        selectedTipArticle = tip
                    } label: {
                        TipListCard(tip: tip)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }


    private var tipTopics: [String] {
        ["Alle Themen"] + Array(Set(discoverTips.map(\.category))).sorted()
    }

    private var filteredTips: [DiscoverTip] {
        tips(for: selectedTipTopic)
    }

    private func tips(for topic: String) -> [DiscoverTip] {
        if topic == "Alle Themen" {
            return discoverTips
        }

        return discoverTips.filter { $0.category == topic }
    }

    private func tipTopicIcon(for topic: String) -> String? {
        switch topic {
        case "Gießen": return "drop"
        case "Licht": return "sun.max"
        case "Erde": return "leaf"
        case "Pflege": return "sparkles"
        case "Pflanzen Basics": return "leaf"
        case "Häufige Fehler": return "exclamationmark.triangle"
        case "Good to know": return "star"
        case "Nachhaltig": return "arrow.3.trianglepath"
        default: return nil
        }
    }

    private func deleteFromWishlist(_ item: WishlistPlantItem) {
        modelContext.delete(item)
    }

    private func moveToCollection(_ item: WishlistPlantItem) {
        wishlistItemForCollection = item
        showsWishlistAddPlant = true
    }
}

struct DiscoverPlantDetail: Identifiable, Hashable {
    let id = UUID()
    let plantName: String
    let scientificName: String
    let imageURL: String?
    let description: String
    let wikiURL: String?
    let minLux: Int?
    let maxLux: Int?
    let minTemp: Int?
    let maxTemp: Int?
    let minHumidity: Int?
    let maxHumidity: Int?
    let maxSoilMoist: Int?

    func withPlantbookData(
        plantName: String,
        scientificName: String,
        imageURL: String?,
        minLux: Int,
        maxLux: Int,
        minTemp: Int,
        maxTemp: Int,
        minHumidity: Int,
        maxHumidity: Int,
        maxSoilMoist: Int
    ) -> DiscoverPlantDetail {
        DiscoverPlantDetail(
            plantName: plantName,
            scientificName: scientificName,
            imageURL: imageURL,
            description: description,
            wikiURL: wikiURL,
            minLux: minLux,
            maxLux: maxLux,
            minTemp: minTemp,
            maxTemp: maxTemp,
            minHumidity: minHumidity,
            maxHumidity: maxHumidity,
            maxSoilMoist: maxSoilMoist
        )
    }

    func withWikipediaData(description: String, imageURL: String?, wikiURL: String?) -> DiscoverPlantDetail {
        DiscoverPlantDetail(
            plantName: plantName,
            scientificName: scientificName,
            imageURL: imageURL,
            description: description,
            wikiURL: wikiURL,
            minLux: minLux,
            maxLux: maxLux,
            minTemp: minTemp,
            maxTemp: maxTemp,
            minHumidity: minHumidity,
            maxHumidity: maxHumidity,
            maxSoilMoist: maxSoilMoist
        )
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

private struct DiscoverPlant: Identifiable {
    let id = UUID()
    let name: String
    let scientificName: String
    let subtitle: String
    let symbol: String
    let tint: Color
    let lightLabel: String
    let waterLabel: String
    let description: String

    var searchKey: String {
        "\(name) \(scientificName) \(subtitle)".lowercased()
    }

    static let samplePlants = [
        DiscoverPlant(name: "Monstera deliciosa", scientificName: "Monstera deliciosa", subtitle: "Fensterblatt", symbol: "camera.macro", tint: Color("HTWGreen"), lightLabel: "Hell bis halbschattig", waterLabel: "Mäßig gießen", description: "Beliebte tropische Zimmerpflanze mit großen Blättern."),
        DiscoverPlant(name: "Ficus lyrata", scientificName: "Ficus lyrata", subtitle: "Geigenfeige", symbol: "tree.fill", tint: Color("HTWGreen"), lightLabel: "Hell", waterLabel: "Mäßig gießen", description: "Statement-Pflanze mit großen geigenförmigen Blättern."),
        DiscoverPlant(name: "Calathea orbifolia", scientificName: "Calathea orbifolia", subtitle: "Korbmarante", symbol: "leaf.fill", tint: Color("DarkGreen"), lightLabel: "Halbschattig", waterLabel: "Regelmäßig gießen", description: "Dekorative Blattschmuckpflanze mit hohem Feuchtigkeitsbedarf."),
        DiscoverPlant(name: "Peperomia obtusifolia", scientificName: "Peperomia obtusifolia", subtitle: "Zwergpfeffer", symbol: "leaf.circle.fill", tint: Color("HTWGreen"), lightLabel: "Hell", waterLabel: "Wenig gießen", description: "Pflegeleichte kompakte Zimmerpflanze."),
        DiscoverPlant(name: "Epipremnum aureum", scientificName: "Epipremnum aureum", subtitle: "Efeutute", symbol: "leaf", tint: Color("HTWGreen"), lightLabel: "Hell bis schattig", waterLabel: "Mäßig gießen", description: "Robuste Rankpflanze, die auch mit weniger Licht zurechtkommt."),
        DiscoverPlant(name: "Pilea peperomioides", scientificName: "Pilea peperomioides", subtitle: "Ufopflanze", symbol: "circle.grid.2x2.fill", tint: Color("HTWGreen"), lightLabel: "Hell", waterLabel: "Mäßig gießen", description: "Kompakte Pflanze mit runden Blättern und schnellem Wachstum."),
        DiscoverPlant(name: "Zamioculcas zamiifolia", scientificName: "Zamioculcas zamiifolia", subtitle: "Glücksfeder", symbol: "leaf.fill", tint: Color("DarkGreen"), lightLabel: "Hell bis schattig", waterLabel: "Wenig gießen", description: "Sehr robuste Zimmerpflanze mit glänzenden Blättern."),
        DiscoverPlant(name: "Sansevieria trifasciata", scientificName: "Sansevieria trifasciata", subtitle: "Bogenhanf", symbol: "cactus", tint: Color("HTWGreen"), lightLabel: "Hell bis schattig", waterLabel: "Wenig gießen", description: "Pflegeleichte Pflanze mit aufrechten, festen Blättern."),
        DiscoverPlant(name: "Spathiphyllum wallisii", scientificName: "Spathiphyllum wallisii", subtitle: "Einblatt", symbol: "camera.macro", tint: Color("HTWGreen"), lightLabel: "Halbschattig", waterLabel: "Regelmäßig gießen", description: "Blühende Zimmerpflanze mit hohem Wasserbedarf."),
        DiscoverPlant(name: "Chlorophytum comosum", scientificName: "Chlorophytum comosum", subtitle: "Grünlilie", symbol: "leaf", tint: Color("HTWGreen"), lightLabel: "Hell bis halbschattig", waterLabel: "Mäßig gießen", description: "Unkomplizierte Pflanze mit langen, gestreiften Blättern."),
        DiscoverPlant(name: "Philodendron hederaceum", scientificName: "Philodendron hederaceum", subtitle: "Herzblatt-Philodendron", symbol: "heart.fill", tint: Color("DarkGreen"), lightLabel: "Hell bis halbschattig", waterLabel: "Mäßig gießen", description: "Rankende Pflanze mit herzförmigen Blättern."),
        DiscoverPlant(name: "Maranta leuconeura", scientificName: "Maranta leuconeura", subtitle: "Gebetspflanze", symbol: "leaf.fill", tint: Color("HTWGreen"), lightLabel: "Halbschattig", waterLabel: "Regelmäßig gießen", description: "Dekorative Blattschmuckpflanze mit beweglichen Blättern."),
        DiscoverPlant(name: "Alocasia amazonica", scientificName: "Alocasia amazonica", subtitle: "Pfeilblatt", symbol: "leaf.fill", tint: Color("DarkGreen"), lightLabel: "Hell", waterLabel: "Regelmäßig gießen", description: "Auffällige tropische Pflanze mit kontrastreichen Blättern."),
        DiscoverPlant(name: "Anthurium andraeanum", scientificName: "Anthurium andraeanum", subtitle: "Flamingoblume", symbol: "camera.macro", tint: Color("HTWGreen"), lightLabel: "Hell", waterLabel: "Mäßig gießen", description: "Blühende Pflanze mit glänzenden Blättern und farbigen Hochblättern."),
        DiscoverPlant(name: "Dracaena fragrans", scientificName: "Dracaena fragrans", subtitle: "Drachenbaum", symbol: "tree.fill", tint: Color("DarkGreen"), lightLabel: "Hell bis halbschattig", waterLabel: "Mäßig gießen", description: "Aufrechte Zimmerpflanze mit pflegeleichtem Charakter."),
        DiscoverPlant(name: "Schefflera arboricola", scientificName: "Schefflera arboricola", subtitle: "Strahlenaralie", symbol: "leaf.circle.fill", tint: Color("HTWGreen"), lightLabel: "Hell", waterLabel: "Mäßig gießen", description: "Buschige Pflanze mit handförmig geteilten Blättern."),
        DiscoverPlant(name: "Hedera helix", scientificName: "Hedera helix", subtitle: "Efeu", symbol: "leaf", tint: Color("DarkGreen"), lightLabel: "Hell bis schattig", waterLabel: "Mäßig gießen", description: "Klassische Hänge- und Rankpflanze für kühlere Standorte."),
        DiscoverPlant(name: "Hoya carnosa", scientificName: "Hoya carnosa", subtitle: "Wachsblume", symbol: "camera.macro", tint: Color("HTWGreen"), lightLabel: "Hell", waterLabel: "Wenig gießen", description: "Sukkulente Rankpflanze mit wachsartigen Blättern."),
        DiscoverPlant(name: "Tradescantia zebrina", scientificName: "Tradescantia zebrina", subtitle: "Zebrakraut", symbol: "leaf.fill", tint: Color("HTWGreen"), lightLabel: "Hell", waterLabel: "Mäßig gießen", description: "Schnell wachsende Hängepflanze mit gestreiften Blättern."),
        DiscoverPlant(name: "Fittonia albivenis", scientificName: "Fittonia albivenis", subtitle: "Mosaikpflanze", symbol: "leaf.fill", tint: Color("DarkGreen"), lightLabel: "Halbschattig", waterLabel: "Regelmäßig gießen", description: "Kleine Pflanze mit auffälligen Blattadern."),
        DiscoverPlant(name: "Begonia maculata", scientificName: "Begonia maculata", subtitle: "Forellenbegonie", symbol: "circle.grid.2x2.fill", tint: Color("HTWGreen"), lightLabel: "Hell", waterLabel: "Mäßig gießen", description: "Dekorative Begonie mit gepunkteten Blättern."),
        DiscoverPlant(name: "Ceropegia woodii", scientificName: "Ceropegia woodii", subtitle: "Leuchterblume", symbol: "heart", tint: Color("HTWGreen"), lightLabel: "Hell", waterLabel: "Wenig gießen", description: "Zarte Hängepflanze mit herzförmigen Blättern."),
        DiscoverPlant(name: "Aeschynanthus radicans", scientificName: "Aeschynanthus radicans", subtitle: "Schamblume", symbol: "camera.macro", tint: Color("HTWGreen"), lightLabel: "Hell", waterLabel: "Mäßig gießen", description: "Hängepflanze mit kräftigen Blüten und glänzenden Blättern."),
        DiscoverPlant(name: "Asplenium nidus", scientificName: "Asplenium nidus", subtitle: "Nestfarn", symbol: "leaf", tint: Color("DarkGreen"), lightLabel: "Halbschattig", waterLabel: "Regelmäßig gießen", description: "Farn mit großen, gewellten Blättern und hoher Luftfeuchte."),
        DiscoverPlant(name: "Nephrolepis exaltata", scientificName: "Nephrolepis exaltata", subtitle: "Schwertfarn", symbol: "leaf", tint: Color("HTWGreen"), lightLabel: "Halbschattig", waterLabel: "Regelmäßig gießen", description: "Klassischer Farn mit feinen Wedeln und Feuchtigkeitsbedarf."),
        DiscoverPlant(name: "Aglaonema commutatum", scientificName: "Aglaonema commutatum", subtitle: "Kolbenfaden", symbol: "leaf.fill", tint: Color("DarkGreen"), lightLabel: "Halbschattig", waterLabel: "Mäßig gießen", description: "Robuste Blattschmuckpflanze für weniger helle Räume."),
        DiscoverPlant(name: "Dieffenbachia seguine", scientificName: "Dieffenbachia seguine", subtitle: "Dieffenbachie", symbol: "leaf.fill", tint: Color("HTWGreen"), lightLabel: "Hell bis halbschattig", waterLabel: "Mäßig gießen", description: "Großblättrige Zimmerpflanze mit auffälliger Zeichnung."),
        DiscoverPlant(name: "Yucca elephantipes", scientificName: "Yucca elephantipes", subtitle: "Yucca-Palme", symbol: "tree.fill", tint: Color("DarkGreen"), lightLabel: "Sehr hell", waterLabel: "Wenig gießen", description: "Sonnenliebende Pflanze mit kräftigem Stamm."),
        DiscoverPlant(name: "Aloe vera", scientificName: "Aloe vera", subtitle: "Echte Aloe", symbol: "cactus", tint: Color("HTWGreen"), lightLabel: "Sehr hell", waterLabel: "Wenig gießen", description: "Sukkulente Heilpflanze mit fleischigen Blättern."),
        DiscoverPlant(name: "Crassula ovata", scientificName: "Crassula ovata", subtitle: "Geldbaum", symbol: "cactus", tint: Color("HTWGreen"), lightLabel: "Sehr hell", waterLabel: "Wenig gießen", description: "Pflegeleichte Sukkulente mit dicken, glänzenden Blättern.")
    ]
}

private struct DiscoverCategory: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String
    let icon: String

    static let sampleCategories = [
        DiscoverCategory(title: "Zimmerpflanzen", subtitle: "128 Pflanzen", icon: "house.fill"),
        DiscoverCategory(title: "Hängepflanzen", subtitle: "56 Pflanzen", icon: "arrow.down.circle.fill"),
        DiscoverCategory(title: "Sukkulenten", subtitle: "42 Pflanzen", icon: "leaf.fill"),
        DiscoverCategory(title: "Pflegeleicht", subtitle: "32 Pflanzen", icon: "checkmark.seal.fill")
    ]
}

private struct TipFilterSelection: Identifiable, Hashable {
    let title: String

    var id: String { title }
}

private struct PlantMyth: Identifiable {
    let id: String
    let title: String
    let shortLabel: String
    let resolution: String

    var badgeColor: Color {
        switch shortLabel {
        case "Mythos": return .red
        case "Teilweise wahr": return Color("HTWOrange")
        case "Wahr": return Color("HTWGreen")
        default: return Color("DarkGreen")
        }
    }

    static let sampleMyths = [
        PlantMyth(id: "ice-water", title: "Eiswürfel sind die perfekte Methode zum Gießen.", shortLabel: "Mythos", resolution: "Klingt praktisch, ist aber riskant: Die Kälte schockt die Wurzeln. Besser ist lauwarmes Wasser, das gleichmäßig in die Erde einzieht."),
        PlantMyth(id: "talking", title: "Mit Pflanzen zu reden hilft ihnen beim Wachsen.", shortLabel: "Teilweise wahr", resolution: "Nicht die Worte selbst helfen, sondern deine Nähe zur Pflanze: Du bemerkst trockene Erde, Schädlinge oder Standortprobleme schneller."),
        PlantMyth(id: "coffee", title: "Kaffeesatz ist ein guter Dünger für alle Pflanzen.", shortLabel: "Teilweise wahr", resolution: "In kleinen Mengen kann Kaffeesatz nützlich sein. Zu viel davon schimmelt jedoch leicht und kann die Erde übersäuern. Verwende ihn nur sparsam und gut getrocknet."),
        PlantMyth(id: "yellow-leaves", title: "Gelbe Blätter bedeuten immer zu wenig Wasser.", shortLabel: "Mythos", resolution: "Gelbe Blätter entstehen oft sogar durch zu viel Wasser. Auch Lichtmangel, Nährstoffmangel oder normale Alterung können die Ursache sein. Prüfe zuerst Erde und Standort."),
        PlantMyth(id: "bedroom", title: "Pflanzen im Schlafzimmer rauben dir nachts den Sauerstoff.", shortLabel: "Mythos", resolution: "Der Sauerstoffverbrauch von Zimmerpflanzen ist nachts sehr gering. Eine Pflanze im Schlafzimmer ist normalerweise unproblematisch und kann den Raum angenehmer machen."),
        PlantMyth(id: "dust", title: "Staub auf Blättern kann der Pflanze schaden.", shortLabel: "Wahr", resolution: "Staub erschwert die Lichtaufnahme und kann das Wachstum bremsen. Wische große Blätter gelegentlich mit einem weichen, leicht feuchten Tuch ab."),
        PlantMyth(id: "repot", title: "Ein größerer Topf ist immer besser.", shortLabel: "Mythos", resolution: "Ein zu großer Topf hält oft zu viel Feuchtigkeit. Dadurch steigt das Risiko für Wurzelfäule. Beim Umtopfen reicht meist eine Topfgröße mehr."),
        PlantMyth(id: "fertilizer", title: "Dünger ersetzt gute Pflege.", shortLabel: "Mythos", resolution: "Dünger hilft nur, wenn Standort, Wasser und Erde passen. Zu viel Dünger kann Wurzeln belasten und die Pflanze zusätzlich stressen.")
    ]
}

private struct DiscoverTipCategory: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String
    let icon: String
    let accent: Color
    let filterTopic: String

    static let sampleCategories = [
        DiscoverTipCategory(title: "Tipps & Tricks", subtitle: "Pflege, die funktioniert", icon: "lightbulb", accent: Color("HTWGreen"), filterTopic: "Alle Themen"),
        DiscoverTipCategory(title: "Pflanzen-Basics", subtitle: "Für Einsteiger:innen", icon: "leaf", accent: .blue, filterTopic: "Pflanzen Basics"),
        DiscoverTipCategory(title: "Mythos oder Wahrheit", subtitle: "Aufgeklärt & getestet", icon: "questionmark.circle", accent: .purple, filterTopic: "Alle Themen"),
        DiscoverTipCategory(title: "Häufige Fehler", subtitle: "Und wie du sie vermeidest", icon: "exclamationmark.triangle", accent: Color("HTWOrange"), filterTopic: "Häufige Fehler"),
        DiscoverTipCategory(title: "Good to know", subtitle: "Erstaunliche Fakten", icon: "star", accent: .yellow.opacity(0.82), filterTopic: "Good to know"),
        DiscoverTipCategory(title: "Nachhaltig", subtitle: "Grün im besten Sinn", icon: "arrow.3.trianglepath", accent: Color("HTWGreen"), filterTopic: "Nachhaltig")
    ]
}

private struct DiscoverTip: Identifiable, Hashable {
    let id = UUID()
    let title: String
    let text: String
    let category: String
    let readTime: String
    let icon: String
    let accent: Color

    static func == (lhs: DiscoverTip, rhs: DiscoverTip) -> Bool {
        lhs.id == rhs.id
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }

    var categoryAccent: Color {
        switch category {
        case "Pflanzen Basics": return .blue
        case "Häufige Fehler": return Color("HTWOrange")
        case "Good to know": return .yellow.opacity(0.82)
        case "Nachhaltig": return Color("HTWGreen")
        default: return Color("HTWGreen")
        }
    }

    var articleSubtitle: String {
        switch category {
        case "Pflanzen Basics": return "Grundlagen einfach erklärt."
        case "Häufige Fehler": return "So vermeidest du typische Pflegeprobleme."
        case "Good to know": return "Wissen, das deine Pflanzenpflege leichter macht."
        case "Nachhaltig": return "Grüner pflegen mit weniger Ressourcen."
        default: return text
        }
    }

    var articleSections: [(title: String, body: String)] {
        switch title {
        case "Gießen lernen - weniger nach Plan, mehr nach Gefühl":
            return [
                ("Regel 1: Lieber selten, dafür gründlich", "Gieß so lange, bis unten Wasser aus dem Topf läuft. Kurze Schlucke befeuchten nur die obere Schicht und lassen die Wurzeln darunter durstig."),
                ("Regel 2: Staunässe vermeiden", "Überschüssiges Wasser nach 15 Minuten aus dem Übertopf kippen. Wurzeln, die dauerhaft im Wasser stehen, faulen."),
                ("Regel 3: Erde prüfen", "Stecke einen Finger ein bis zwei Zentimeter tief in die Erde. Erst wenn sie dort trocken ist, braucht die Pflanze meistens neues Wasser.")
            ]
        case "Der richtige Standort für deine Pflanze":
            return [
                ("Licht beobachten", "Helle Standorte sind oft gut, direkte Mittagssonne kann empfindliche Blätter aber verbrennen."),
                ("Temperatur stabil halten", "Vermeide Zugluft, kalte Fensterbänke und direkte Heizungsluft. Viele Zimmerpflanzen mögen gleichmäßige Bedingungen."),
                ("Pflanze reagieren lassen", "Blasse Blätter, lange dünne Triebe oder braune Flecken zeigen dir, dass der Standort angepasst werden sollte.")
            ]
        case "Erde, Topf und Umtopfen einfach erklärt":
            return [
                ("Passende Erde wählen", "Lockere Erde mit guter Struktur hält Wasser, ohne die Wurzeln dauerhaft nass zu machen."),
                ("Drainage ermöglichen", "Ein Topf mit Abflussloch verhindert, dass Wasser unten stehen bleibt."),
                ("Schonend umtopfen", "Topfe am besten im Frühling um und wähle nur eine leicht größere Topfgröße.")
            ]
        case "Überwässern":
            return [
                ("Typische Zeichen", "Gelbe, weiche Blätter und muffige Erde sind häufige Hinweise auf zu viel Wasser."),
                ("Sofort reagieren", "Lass die Erde antrocknen, entferne stehendes Wasser und prüfe, ob der Topf ein Abflussloch hat."),
                ("Vorbeugen", "Gieße nach Erdfeuchte statt nach Kalender und passe die Menge an Jahreszeit und Standort an.")
            ]
        case "Falscher Standort":
            return [
                ("Zu wenig Licht", "Lange, dünne Triebe und kleine neue Blätter deuten oft auf Lichtmangel hin."),
                ("Zu viel Sonne", "Braune trockene Flecken können entstehen, wenn Blätter direkte Mittagssonne abbekommen."),
                ("Besser umstellen", "Verändere den Standort schrittweise und beobachte neue Blätter über mehrere Wochen.")
            ]
        case "Wasser sparen":
            return [
                ("Zur richtigen Zeit gießen", "Morgens oder abends verdunstet weniger Wasser und die Pflanze kann Feuchtigkeit besser aufnehmen."),
                ("Gründlich statt häufig", "Selteneres, durchdringendes Gießen stärkt Wurzeln und spart Wasser."),
                ("Regenwasser nutzen", "Wenn möglich, sammle Regenwasser. Es ist weich und für viele Zimmerpflanzen gut verträglich.")
            ]
        default:
            return [
                ("Warum das wichtig ist", text),
                ("So setzt du es um", "Beobachte deine Pflanze regelmäßig und passe Pflege, Standort und Wassermenge an ihre sichtbaren Signale an."),
                ("Woran du Fortschritt erkennst", "Neue gesunde Blätter, stabile Triebe und gleichmäßig feuchte Erde zeigen, dass die Pflege besser passt.")
            ]
        }
    }

    var proTip: String {
        switch title {
        case "Gießen lernen - weniger nach Plan, mehr nach Gefühl": return "Zimmertemperatur-Wasser nutzen. Eiskaltes Wasser ist ein Schock für die Wurzeln."
        case "Licht verstehen": return "Drehe die Pflanze alle paar Wochen leicht, damit sie gleichmäßig wächst."
        case "Dünger ist kein Ersatz für gute Pflege": return "Dünge nur in der Wachstumszeit und nie auf komplett trockene Erde."
        default: return "Kleine Veränderungen wirken besser als radikale Pflegewechsel. Beobachte die Pflanze nach jeder Anpassung ein paar Tage."
        }
    }

    static let sampleTips = [
        DiscoverTip(title: "Der richtige Standort für deine Pflanze", text: "Beobachte Licht, vermeide pralle Mittagssonne und halte Abstand zu Heizung und Zugluft.", category: "Pflanzen Basics", readTime: "4 Min. Lesezeit", icon: "sun.max.fill", accent: Color("HTWOrange")),
        DiscoverTip(title: "Gießen lernen - weniger nach Plan, mehr nach Gefühl", text: "Prüfe zuerst die Erde, gieße gründlich und entferne Wasser aus dem Übertopf.", category: "Pflanzen Basics", readTime: "4 Min. Lesezeit", icon: "drop", accent: .blue),
        DiscoverTip(title: "Erde, Topf und Umtopfen einfach erklärt", text: "Die Erde muss zur Pflanze passen, der Topf braucht Abflusslöcher und Umtopfen gelingt im Frühling am besten.", category: "Pflanzen Basics", readTime: "5 Min. Lesezeit", icon: "leaf.fill", accent: Color("HTWGreen")),
        DiscoverTip(title: "Wie oft sollte ich gießen?", text: "Es gibt keine feste Regel. Finger-Test, Topfgewicht, Licht und Pflanzenart geben bessere Hinweise.", category: "Pflanzen Basics", readTime: "3 Min. Lesezeit", icon: "drop.fill", accent: .blue),
        DiscoverTip(title: "Licht verstehen", text: "Hell indirekt, Halbschatten und volle Sonne bedeuten unterschiedliche Standorte und Risiken für Blattverbrennungen.", category: "Pflanzen Basics", readTime: "3 Min. Lesezeit", icon: "sun.max.fill", accent: Color("HTWOrange")),
        DiscoverTip(title: "Der richtige Topf", text: "Drainagelöcher sind essenziell. Wähle beim Umtopfen nur zwei bis drei Zentimeter mehr Durchmesser.", category: "Pflanzen Basics", readTime: "3 Min. Lesezeit", icon: "shippingbox.fill", accent: Color("HTWGreen")),
        DiscoverTip(title: "Überwässern", text: "Dauerhaft nasse Erde nimmt Wurzeln Sauerstoff und führt oft zu gelben, schlaffen Blättern.", category: "Häufige Fehler", readTime: "3 Min. Lesezeit", icon: "exclamationmark.triangle", accent: Color("HTWOrange")),
        DiscoverTip(title: "Falscher Standort", text: "Zu dunkel führt zu langen schwachen Trieben, direkte Mittagssonne kann Blätter verbrennen.", category: "Häufige Fehler", readTime: "3 Min. Lesezeit", icon: "location.fill", accent: Color("HTWOrange")),
        DiscoverTip(title: "Staub auf Blättern kann Pflanzen schwächen", text: "Staub reduziert die Lichtaufnahme. Wische große Blätter sanft ab und kontrolliere dabei Schädlinge.", category: "Good to know", readTime: "4 Min. Lesezeit", icon: "sparkles", accent: Color("HTWGreen")),
        DiscoverTip(title: "Pflanzen wachsen nicht das ganze Jahr gleich stark", text: "Im Winter brauchen viele Pflanzen weniger Wasser und Dünger, aber weiterhin einen hellen Standort.", category: "Good to know", readTime: "4 Min. Lesezeit", icon: "calendar", accent: Color("HTWGreen")),
        DiscoverTip(title: "Luftfeuchtigkeit ist für viele Zimmerpflanzen wichtig", text: "Braune Blattspitzen können auf trockene Luft hindeuten. Tropische Pflanzen mögen gleichmäßige, feuchtere Luft.", category: "Good to know", readTime: "5 Min. Lesezeit", icon: "humidity", accent: .blue),
        DiscoverTip(title: "Dünger ist kein Ersatz für gute Pflege", text: "Prüfe zuerst Standort, Wasser und Erde. Zu viel Dünger kann Wurzeln belasten.", category: "Good to know", readTime: "4 Min. Lesezeit", icon: "leaf.circle.fill", accent: Color("HTWGreen")),
        DiscoverTip(title: "Wasser sparen", text: "Gieße morgens oder abends, lieber seltener und gründlich, und nutze wenn möglich Regenwasser.", category: "Nachhaltig", readTime: "5 Min. Lesezeit", icon: "drop.fill", accent: .blue),
        DiscoverTip(title: "Pflanzen vermehren statt neu kaufen", text: "Stecklinge, Ableger und Samen sparen Geld, Verpackung und Transportwege.", category: "Nachhaltig", readTime: "4 Min. Lesezeit", icon: "leaf.fill", accent: Color("HTWGreen")),
        DiscoverTip(title: "Keine chemischen Pestizide", text: "Kontrolliere Pflanzen früh, nutze natürliche Mittel gezielt und fördere Nützlinge.", category: "Nachhaltig", readTime: "5 Min. Lesezeit", icon: "shield.fill", accent: Color("HTWGreen")),
        DiscoverTip(title: "Ableger richtig bewurzeln", text: "Viele Pflanzen lassen sich im Wasser oder direkt in Erde vermehren, wenn der Trieb gesund ist.", category: "Nachhaltig", readTime: "4 Min. Lesezeit", icon: "scissors", accent: Color("HTWGreen")),
        DiscoverTip(title: "Alte Erde sinnvoll wiederverwenden", text: "Lockere alte Erde auf, entferne Wurzelreste und mische frische Strukturstoffe unter.", category: "Nachhaltig", readTime: "4 Min. Lesezeit", icon: "arrow.3.trianglepath", accent: Color("HTWGreen")),
        DiscoverTip(title: "Schädlinge früh erkennen", text: "Kontrolliere Blattunterseiten regelmäßig, damit Wollläuse, Thripse oder Spinnmilben nicht unbemerkt bleiben.", category: "Häufige Fehler", readTime: "4 Min. Lesezeit", icon: "magnifyingglass", accent: Color("HTWOrange")),
        DiscoverTip(title: "Wurzelfäule vermeiden", text: "Lockere Erde, Abflusslöcher und vorsichtiges Gießen schützen die Wurzeln vor dauerhafter Nässe.", category: "Häufige Fehler", readTime: "4 Min. Lesezeit", icon: "drop.triangle", accent: Color("HTWOrange")),
        DiscoverTip(title: "Dünger richtig dosieren", text: "Mehr Dünger bedeutet nicht mehr Wachstum. Zu hohe Mengen können Wurzeln und Blätter belasten.", category: "Häufige Fehler", readTime: "3 Min. Lesezeit", icon: "leaf.circle.fill", accent: Color("HTWOrange")),
        DiscoverTip(title: "Luftzug erkennen", text: "Kalte Zugluft stresst viele Zimmerpflanzen und kann zu eingerollten oder braunen Blättern führen.", category: "Häufige Fehler", readTime: "3 Min. Lesezeit", icon: "wind", accent: Color("HTWOrange")),
        DiscoverTip(title: "Umtopfen nach dem Kauf", text: "Neue Pflanzen dürfen erst ankommen. Topfe sie nur sofort um, wenn Erde oder Topf sichtbar problematisch sind.", category: "Pflanzen Basics", readTime: "4 Min. Lesezeit", icon: "shippingbox.fill", accent: Color("HTWGreen")),
        DiscoverTip(title: "Direkte Sonne richtig einschätzen", text: "Ein Südfenster ist nicht für jede Pflanze ideal. Beobachte Hitze, Schattenwurf und Blattreaktionen.", category: "Pflanzen Basics", readTime: "3 Min. Lesezeit", icon: "sun.max.fill", accent: Color("HTWOrange")),
        DiscoverTip(title: "Zimmerpflanzen im Winter", text: "Weniger Licht bedeutet langsameres Wachstum. Viele Pflanzen brauchen dann weniger Wasser und kaum Dünger.", category: "Good to know", readTime: "4 Min. Lesezeit", icon: "snowflake", accent: .blue),
        DiscoverTip(title: "Neue Blätter richtig deuten", text: "Frische Blätter sind oft heller oder weicher. Das ist normal, solange sie später kräftiger werden.", category: "Good to know", readTime: "3 Min. Lesezeit", icon: "leaf.fill", accent: Color("HTWGreen"))
    ]
}

private struct DiscoverPlantCard: View {
    let plant: DiscoverPlant
    let imageURL: String?
    let cardWidth: CGFloat?
    let isOnWishlist: Bool
    let onToggleWishlist: () -> Void
    let onOpenDetail: () -> Void
    let onLoadPreviewImage: () async -> Void

    private var plantPreviewImage: some View {
        GeometryReader { proxy in
            Group {
                if let imageURL = imageURL, let url = URL(string: imageURL) {
                    AsyncImage(url: url) { phase in
                        switch phase {
                        case .empty:
                            PlantArtwork(symbol: plant.symbol, color: plant.tint)
                                .overlay(ProgressView().tint(Color("HTWGreen")))
                        case .success(let image):
                            image
                                .resizable()
                                .scaledToFill()
                                .frame(width: proxy.size.width, height: proxy.size.height)
                                .clipped()
                        case .failure:
                            PlantArtwork(symbol: plant.symbol, color: plant.tint)
                        @unknown default:
                            PlantArtwork(symbol: plant.symbol, color: plant.tint)
                        }
                    }
                } else {
                    PlantArtwork(symbol: plant.symbol, color: plant.tint)
                }
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
            .clipped()
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            plantPreviewImage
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
                Text(plant.name)
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(Color("DarkGreen"))
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)

                Text(plant.subtitle)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(Color("DarkGreen").opacity(0.58))
                    .lineLimit(1)

                Label(plant.lightLabel, systemImage: "sun.max.fill")
                    .foregroundColor(Color("HTWOrange"))
                    .lineLimit(1)
                    .truncationMode(.tail)
                Label(plant.waterLabel, systemImage: "drop")
                    .foregroundColor(Color("DarkGreen").opacity(0.64))
                    .lineLimit(1)
                    .truncationMode(.tail)
            }
            .font(.system(size: 10, weight: .medium))
            .padding(10)
            .frame(maxWidth: .infinity, minHeight: 94, alignment: .topLeading)
            .background(.ultraThinMaterial)
        }
        .frame(width: cardWidth)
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

private struct DiscoverCategoryCard: View {
    let category: DiscoverCategory

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: category.icon)
                .font(.system(size: 26, weight: .semibold))
                .foregroundColor(Color("HTWGreen"))
                .frame(height: 30)

            Text(category.title)
                .font(.system(size: 11, weight: .bold))
                .foregroundColor(Color("DarkGreen"))
                .lineLimit(1)
                .minimumScaleFactor(0.65)

            Text(category.subtitle)
                .font(.system(size: 10, weight: .medium))
                .foregroundColor(Color("DarkGreen").opacity(0.56))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 8)
        .frame(maxWidth: .infinity)
        .glassBox(cornerRadius: 8)
    }
}

private struct MythTipsDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var expandedMythIDs: Set<String> = []

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 16) {
                header

                VStack(spacing: 12) {
                    ForEach(PlantMyth.sampleMyths) { myth in
                        MythTipCard(
                            myth: myth,
                            isExpanded: expandedMythIDs.contains(myth.id),
                            onToggle: { toggleMyth(myth) }
                        )
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 54)
            .padding(.bottom, 116)
        }
        .background(BackgroundView())
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
        .simultaneousGesture(
            DragGesture(minimumDistance: 16)
                .onEnded { value in
                    guard value.startLocation.x < 70,
                          value.translation.width > 80,
                          abs(value.translation.height) < 60 else { return }
                    dismiss()
                }
        )
    }

    private var header: some View {
        HStack(spacing: 10) {
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(Color("DarkGreen"))
                    .frame(width: 34, height: 34)
                    .background(.ultraThinMaterial)
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)

            VStack(alignment: .leading, spacing: 3) {
                Text("Mythos oder Wahrheit")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(Color("DarkGreen"))

                Text("Aufgeklärt & getestet")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(Color("DarkGreen").opacity(0.62))
            }

            Spacer()
        }
    }

    private func toggleMyth(_ myth: PlantMyth) {
        if expandedMythIDs.contains(myth.id) {
            expandedMythIDs.remove(myth.id)
        } else {
            expandedMythIDs.insert(myth.id)
        }
    }
}

private struct MythTipCard: View {
    let myth: PlantMyth
    let isExpanded: Bool
    let onToggle: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 6) {
                Image(systemName: "questionmark.circle")
                Text("MYTHOS ODER WAHRHEIT")
            }
            .font(.system(size: 11, weight: .bold))
            .foregroundColor(.purple.opacity(0.78))

            Text("„\(myth.title)“")
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(Color("DarkGreen"))
                .fixedSize(horizontal: false, vertical: true)

            if isExpanded {
                Text(myth.resolution)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(Color("DarkGreen").opacity(0.62))
                    .lineSpacing(3)
                    .fixedSize(horizontal: false, vertical: true)

                Text(myth.shortLabel)
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(myth.badgeColor)
                    .clipShape(Capsule())
            } else {
                Button(action: onToggle) {
                    HStack(spacing: 5) {
                        Text("Tippen zum Auflösen")
                        Image(systemName: "arrow.right")
                    }
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(Color("HTWGreen"))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .overlay(alignment: .leading) {
            RoundedRectangle(cornerRadius: 8)
                .fill(.purple.opacity(0.72))
                .frame(width: 4)
        }
        .shadow(color: Color("DarkGreen").opacity(0.06), radius: 10, x: 0, y: 5)
        .animation(.easeInOut(duration: 0.2), value: isExpanded)
    }
}

private struct TipCategoryCard: View {
    let category: DiscoverTipCategory

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: category.icon)
                .font(.system(size: 17, weight: .bold))
                .foregroundColor(category.accent)
                .frame(width: 34, height: 34)
                .background(category.accent.opacity(0.12))
                .clipShape(Circle())

            Spacer(minLength: 2)

            VStack(alignment: .leading, spacing: 3) {
                Text(category.title)
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(Color("DarkGreen"))
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)

                Text(category.subtitle)
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundColor(Color("DarkGreen").opacity(0.48))
                    .lineLimit(1)
                    .minimumScaleFactor(0.78)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, minHeight: 118, alignment: .leading)
        .background(Color.white.opacity(0.86))
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .shadow(color: Color("DarkGreen").opacity(0.05), radius: 8, x: 0, y: 4)
    }
}

private struct FeaturedTipCard: View {
    let tip: DiscoverTip

    var body: some View {
        HStack(spacing: 0) {
            tipVisual
                .frame(width: 118)

            VStack(alignment: .leading, spacing: 8) {
                tipCategoryLabel

                Text(tip.title)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(Color("DarkGreen"))
                    .lineLimit(4)
                    .fixedSize(horizontal: false, vertical: true)

                Text(tip.text)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(Color("DarkGreen").opacity(0.58))
                    .lineLimit(3)

                HStack(spacing: 5) {
                    Text("Mehr erfahren")
                    Image(systemName: "arrow.right")
                }
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(Color("HTWGreen"))
                .padding(.top, 2)
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(maxWidth: .infinity, minHeight: 178)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .shadow(color: Color("DarkGreen").opacity(0.08), radius: 12, x: 0, y: 6)
    }

    private var tipCategoryLabel: some View {
        HStack(spacing: 5) {
            Image(systemName: tip.icon)
            Text(tip.category)
        }
        .font(.system(size: 12, weight: .bold))
        .foregroundColor(tip.categoryAccent)
    }

    private var tipVisual: some View {
        ZStack {
            LinearGradient(
                colors: [tip.categoryAccent.opacity(0.18), Color("HTWGreen").opacity(0.06)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            Image(systemName: "leaf")
                .font(.system(size: 50, weight: .medium))
                .foregroundColor(Color("HTWGreen").opacity(0.38))
        }
    }
}

private struct TipListCard: View {
    let tip: DiscoverTip

    var body: some View {
        HStack(spacing: 12) {
            tipVisual
                .frame(width: 88)

            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 5) {
                    Image(systemName: tip.icon)
                    Text(tip.category)
                }
                .font(.system(size: 11, weight: .bold))
                .foregroundColor(tip.categoryAccent)

                Text(tip.title)
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(Color("DarkGreen"))
                    .lineLimit(3)
                    .fixedSize(horizontal: false, vertical: true)

                HStack(spacing: 5) {
                    Image(systemName: "clock")
                    Text(tip.readTime)
                }
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(Color("DarkGreen").opacity(0.46))
            }

        }
        .padding(12)
        .frame(maxWidth: .infinity, minHeight: 104, alignment: .leading)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .overlay(alignment: .leading) {
            RoundedRectangle(cornerRadius: 8)
                .fill(tip.categoryAccent)
                .frame(width: 4)
        }
        .shadow(color: Color("DarkGreen").opacity(0.06), radius: 10, x: 0, y: 5)
    }

    private var tipVisual: some View {
        ZStack {
            LinearGradient(
                colors: [tip.categoryAccent.opacity(0.16), Color("HTWGreen").opacity(0.05)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            Image(systemName: "leaf")
                .font(.system(size: 30, weight: .medium))
                .foregroundColor(Color("HTWGreen").opacity(0.36))
        }
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }
}

private struct DiscoverTipCard: View {
    let tip: DiscoverTip

    var body: some View {
        HStack(spacing: 10) {
            RoundedRectangle(cornerRadius: 8)
                .fill(tip.categoryAccent.opacity(0.14))
                .frame(width: 58, height: 76)
                .overlay {
                    Image(systemName: tip.icon)
                        .font(.system(size: 24, weight: .semibold))
                        .foregroundColor(tip.categoryAccent)
                }

            VStack(alignment: .leading, spacing: 5) {
                Text(tip.title)
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(Color("DarkGreen"))
                    .lineLimit(3)
                    .fixedSize(horizontal: false, vertical: true)

                Text(tip.text)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(Color("DarkGreen").opacity(0.58))
                    .lineLimit(2)

                HStack(spacing: 4) {
                    Text("Mehr erfahren")
                    Image(systemName: "arrow.right")
                }
                .font(.system(size: 10, weight: .bold))
                .foregroundColor(Color("HTWGreen"))
            }
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassBox(cornerRadius: 8)
    }
}

private struct PlantQuizQuestion: Identifiable {
    let id = UUID()
    let question: String
    let answers: [String]
    let correctAnswer: String
    let explanation: String
}

private struct PlantQuizView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var currentQuestionIndex = 0
    @State private var score = 0
    @State private var selectedAnswer: String?
    @State private var isFinished = false

    private let questions = [
        PlantQuizQuestion(
            question: "Woran erkennst du am sichersten, dass deine Pflanze Wasser braucht?",
            answers: ["Die Blätter sind grün", "Die obere Erde ist trocken", "Es ist Sonntag"],
            correctAnswer: "Die obere Erde ist trocken",
            explanation: "Die obere Erdschicht zeigt dir besser als ein fester Wochentag, ob deine Pflanze gerade Wasser braucht."
        ),
        PlantQuizQuestion(
            question: "Was solltest du nach dem Gießen aus dem Übertopf entfernen?",
            answers: ["Stehendes Wasser", "Alle Blätter", "Die oberste Erdschicht"],
            correctAnswer: "Stehendes Wasser",
            explanation: "Stehendes Wasser kann die Wurzeln dauerhaft nass halten und dadurch Wurzelfäule begünstigen."
        ),
        PlantQuizQuestion(
            question: "Wann wachsen viele Zimmerpflanzen langsamer?",
            answers: ["Im Winter", "Direkt nach jedem Gießen", "Nur bei Regen"],
            correctAnswer: "Im Winter",
            explanation: "Im Winter bekommen viele Zimmerpflanzen weniger Licht und brauchen deshalb oft weniger Wasser und Dünger."
        )
    ]

    var body: some View {
        ZStack {
            BackgroundView()
                .ignoresSafeArea()

            if isFinished {
                quizResult
            } else {
                quizQuestion
            }
        }
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
        .contentShape(Rectangle())
        .highPriorityGesture(
            DragGesture(minimumDistance: 16)
                .onEnded { value in
                    guard value.startLocation.x < 70,
                          value.translation.width > 80,
                          abs(value.translation.height) < 70 else { return }
                    dismiss()
                }
        )
    }

    private var quizQuestion: some View {
        VStack(alignment: .leading, spacing: 18) {
            quizHeader

            Text("PFLANZEN-QUIZ")
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(Color("HTWGreen"))
                .padding(.top, 12)

            let question = questions[currentQuestionIndex]

            Text(question.question)
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(Color("DarkGreen"))
                .fixedSize(horizontal: false, vertical: true)

            VStack(spacing: 12) {
                ForEach(question.answers, id: \.self) { answer in
                    Button {
                        selectAnswer(answer)
                    } label: {
                        HStack(spacing: 10) {
                            Text(answer)
                                .frame(maxWidth: .infinity, alignment: .leading)

                            if let icon = answerIcon(for: answer, in: question) {
                                Image(systemName: icon)
                            }
                        }
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(answerForegroundColor(for: answer, in: question))
                        .padding(.horizontal, 16)
                        .padding(.vertical, 14)
                        .background(answerBackgroundColor(for: answer, in: question))
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    .disabled(selectedAnswer != nil)
                }
            }

            if let selectedAnswer {
                quizExplanation(for: question, selectedAnswer: selectedAnswer)
                nextQuestionButton
            }

            Spacer()
        }
        .padding(.horizontal, 22)
        .padding(.top, 54)
        .padding(.bottom, 36)
    }

    private func quizExplanation(for question: PlantQuizQuestion, selectedAnswer: String) -> some View {
        let isCorrect = selectedAnswer == question.correctAnswer

        return VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: isCorrect ? "checkmark.circle.fill" : "xmark.circle.fill")
                Text(isCorrect ? "Richtig" : "Leider falsch")
            }
            .font(.system(size: 15, weight: .bold))
            .foregroundColor(isCorrect ? Color("HTWGreen") : .red.opacity(0.78))

            Text(question.explanation)
                .font(.system(size: 14, weight: .semibold))
                .lineSpacing(3)
                .foregroundColor(Color("DarkGreen").opacity(0.68))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }

    private var nextQuestionButton: some View {
        Button {
            advanceQuiz()
        } label: {
            HStack {
                Text(currentQuestionIndex == questions.count - 1 ? "Ergebnis anzeigen" : "Weiter")
                Image(systemName: "arrow.right")
            }
            .font(.system(size: 15, weight: .bold))
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(Color("HTWGreen"))
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private func answerBackgroundColor(for answer: String, in question: PlantQuizQuestion) -> Color {
        guard let selectedAnswer else { return Color("DarkGreen").opacity(0.06) }

        if answer == question.correctAnswer {
            return Color("HTWGreen").opacity(0.18)
        }

        if answer == selectedAnswer {
            return Color.red.opacity(0.14)
        }

        return Color("DarkGreen").opacity(0.06)
    }

    private func answerForegroundColor(for answer: String, in question: PlantQuizQuestion) -> Color {
        guard let selectedAnswer else { return Color("DarkGreen") }

        if answer == question.correctAnswer {
            return Color("HTWGreen")
        }

        if answer == selectedAnswer {
            return .red.opacity(0.82)
        }

        return Color("DarkGreen").opacity(0.46)
    }

    private func answerIcon(for answer: String, in question: PlantQuizQuestion) -> String? {
        guard let selectedAnswer else { return nil }

        if answer == question.correctAnswer {
            return "checkmark.circle.fill"
        }

        if answer == selectedAnswer {
            return "xmark.circle.fill"
        }

        return nil
    }

    private var quizHeader: some View {
        HStack {
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(Color("DarkGreen"))
                    .frame(width: 42, height: 42)
                    .background(Color.white.opacity(0.82))
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)

            Spacer()

            Text("\(currentQuestionIndex + 1)/\(questions.count)")
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(Color("DarkGreen").opacity(0.62))
        }
    }

    private var quizResult: some View {
        VStack(spacing: 18) {
            Spacer()

            Image(systemName: "sprout.fill")
                .font(.system(size: 46, weight: .bold))
                .foregroundColor(Color("HTWGreen"))

            Text("\(score) / \(questions.count)")
                .font(.system(size: 34, weight: .bold))
                .foregroundColor(Color("DarkGreen"))

            Text(resultText)
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(Color("DarkGreen").opacity(0.62))
                .multilineTextAlignment(.center)

            Button("Nochmal spielen") {
                restartQuiz()
            }
            .font(.system(size: 14, weight: .bold))
            .foregroundColor(Color("DarkGreen"))
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .background(.ultraThinMaterial)
            .clipShape(Capsule())
            .padding(.top, 8)

            Button("Zurück zum Entdecken") {
                dismiss()
            }
            .font(.system(size: 14, weight: .semibold))
            .foregroundColor(Color("DarkGreen").opacity(0.7))

            Spacer()
        }
        .padding(.horizontal, 30)
    }

    private var resultText: String {
        score == questions.count ? "Sehr gut - du kennst dich schon richtig gut aus." : "Gut gemacht - ein paar Pflegetipps kannst du noch entdecken."
    }

    private func selectAnswer(_ answer: String) {
        guard selectedAnswer == nil else { return }

        selectedAnswer = answer
        if answer == questions[currentQuestionIndex].correctAnswer {
            score += 1
        }
    }

    private func advanceQuiz() {
        if currentQuestionIndex == questions.count - 1 {
            isFinished = true
        } else {
            currentQuestionIndex += 1
            selectedAnswer = nil
        }
    }

    private func restartQuiz() {
        currentQuestionIndex = 0
        score = 0
        selectedAnswer = nil
        isFinished = false
    }
}

private struct TipFilterDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var selectedTipArticle: DiscoverTip?

    let title: String
    let tips: [DiscoverTip]

    private var displayTitle: String {
        title == "Alle Themen" ? "Alle Tipps" : title
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                header

                VStack(spacing: 12) {
                    ForEach(tips) { tip in
                        Button {
                            selectedTipArticle = tip
                        } label: {
                            TipListCard(tip: tip)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 54)
            .padding(.bottom, 116)
        }
        .background(BackgroundView())
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
        .navigationDestination(item: $selectedTipArticle) { tip in
            TipArticleDetailView(tip: tip) {
                selectedTipArticle = nil
            }
        }
        .simultaneousGesture(
            DragGesture(minimumDistance: 16)
                .onEnded { value in
                    guard selectedTipArticle == nil,
                          value.startLocation.x < 70,
                          value.translation.width > 80,
                          abs(value.translation.height) < 60 else { return }
                    dismiss()
                }
        )
    }

    private var header: some View {
        HStack(alignment: .top, spacing: 14) {
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(Color("DarkGreen"))
                    .frame(width: 42, height: 42)
                    .background(Color.white.opacity(0.82))
                    .clipShape(Circle())
                    .shadow(color: Color("DarkGreen").opacity(0.08), radius: 8, x: 0, y: 4)
            }
            .buttonStyle(.plain)

            VStack(alignment: .leading, spacing: 6) {
                Text(displayTitle)
                    .font(.system(size: 29, weight: .bold))
                    .foregroundColor(Color("DarkGreen"))
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)

                Text("\(tips.count) Artikel")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(Color("DarkGreen").opacity(0.58))
            }

            Spacer()
        }
    }
}

private struct TipArticleDetailView: View {
    let tip: DiscoverTip
    let onClose: () -> Void

    @State private var helpfulSelection: HelpfulSelection?

    private enum HelpfulSelection {
        case yes
        case okay
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 0) {
                articleHeader

                VStack(alignment: .leading, spacing: 22) {
                    categoryLabel

                    Text(tip.title)
                        .font(.system(size: 27, weight: .bold))
                        .foregroundColor(Color("DarkGreen"))
                        .fixedSize(horizontal: false, vertical: true)

                    metaRow

                    Divider()
                        .background(Color("DarkGreen").opacity(0.12))

                    Text(tip.articleSubtitle)
                        .font(.system(size: 17, weight: .bold))
                        .foregroundColor(Color("DarkGreen").opacity(0.62))
                        .fixedSize(horizontal: false, vertical: true)

                    Text(tip.text)
                        .font(.system(size: 17, weight: .medium))
                        .lineSpacing(5)
                        .foregroundColor(Color("DarkGreen").opacity(0.66))
                        .fixedSize(horizontal: false, vertical: true)

                    VStack(alignment: .leading, spacing: 20) {
                        ForEach(tip.articleSections, id: \.title) { section in
                            VStack(alignment: .leading, spacing: 9) {
                                Text(section.title)
                                    .font(.system(size: 19, weight: .bold))
                                    .foregroundColor(Color("DarkGreen"))

                                Text(section.body)
                                    .font(.system(size: 16, weight: .medium))
                                    .lineSpacing(5)
                                    .foregroundColor(Color("DarkGreen").opacity(0.66))
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                    }

                    proTipBox
                    helpfulBox
                }
                .padding(22)
                .background(.ultraThinMaterial)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                .padding(.horizontal, 16)
                .padding(.top, 12)
            }
            .padding(.bottom, 40)
        }
        .background(BackgroundView())
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
        .contentShape(Rectangle())
        .simultaneousGesture(
            DragGesture(minimumDistance: 16)
                .onEnded { value in
                    guard value.startLocation.x < 70,
                          value.translation.width > 80,
                          abs(value.translation.height) < 70 else { return }
                    onClose()
                }
        )
    }

    private var articleHeader: some View {
        ZStack(alignment: .topLeading) {
            Color("DarkGreen")
                .opacity(0.16)
                .frame(height: 96)
                .clipShape(
                    UnevenRoundedRectangle(
                        topLeadingRadius: 0,
                        bottomLeadingRadius: 0,
                        bottomTrailingRadius: 42,
                        topTrailingRadius: 0,
                        style: .continuous
                    )
                )

            Button {
                onClose()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(Color("DarkGreen"))
                    .frame(width: 42, height: 42)
                    .background(Color.white.opacity(0.86))
                    .clipShape(Circle())
                    .shadow(color: Color("DarkGreen").opacity(0.08), radius: 8, x: 0, y: 4)
            }
            .buttonStyle(.plain)
            .padding(.top, 52)
            .padding(.leading, 18)
        }
    }

    private var categoryLabel: some View {
        HStack(spacing: 6) {
            Image(systemName: tip.icon)
            Text(tip.category)
        }
        .font(.system(size: 14, weight: .bold))
        .foregroundColor(tip.categoryAccent)
    }

    private var metaRow: some View {
        HStack(spacing: 16) {
            Label(tip.readTime, systemImage: "clock")
            Label("Pflanzbar Redaktion", systemImage: "leaf")
        }
        .font(.system(size: 14, weight: .semibold))
        .foregroundColor(Color("DarkGreen").opacity(0.44))
    }

    private var proTipBox: some View {
        HStack(alignment: .top, spacing: 13) {
            Image(systemName: "lightbulb")
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(Color("HTWGreen"))
                .frame(width: 30, height: 30)

            VStack(alignment: .leading, spacing: 5) {
                Text("PROFI-TIPP")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(Color("HTWGreen"))

                Text(tip.proTip)
                    .font(.system(size: 15, weight: .semibold))
                    .lineSpacing(3)
                    .foregroundColor(Color("DarkGreen").opacity(0.72))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color("HTWGreen").opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }

    private var helpfulBox: some View {
        VStack(spacing: 14) {
            Text("War das hilfreich?")
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(Color("DarkGreen"))

            HStack(spacing: 12) {
                helpfulButton(title: "Ja", icon: "heart", selection: .yes)
                helpfulButton(title: "Geht so", icon: nil, selection: .okay)
            }

            if helpfulSelection != nil {
                Text("Danke für dein Feedback.")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(Color("DarkGreen").opacity(0.54))
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .shadow(color: Color("DarkGreen").opacity(0.06), radius: 10, x: 0, y: 5)
    }

    private func helpfulButton(title: String, icon: String?, selection: HelpfulSelection) -> some View {
        let isSelected = helpfulSelection == selection

        return Button {
            withAnimation(.easeInOut(duration: 0.2)) {
                helpfulSelection = selection
            }
        } label: {
            HStack(spacing: 6) {
                if let icon {
                    Image(systemName: icon)
                }
                Text(title)
            }
            .font(.system(size: 14, weight: .bold))
            .foregroundColor(isSelected ? .white : Color("DarkGreen").opacity(0.72))
            .padding(.horizontal, 22)
            .padding(.vertical, 10)
            .background(isSelected ? Color("HTWGreen") : Color.white.opacity(0.86))
            .clipShape(Capsule())
            .overlay {
                Capsule()
                    .stroke(isSelected ? Color("HTWGreen") : Color("DarkGreen").opacity(0.12), lineWidth: 1)
            }
        }
        .buttonStyle(.plain)
    }
}

private struct WishlistPlantCard: View {
    let item: WishlistPlantItem
    let onOpenDetail: () -> Void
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
                            .fill(.ultraThinMaterial)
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
            .background(.ultraThinMaterial)
        }
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .shadow(color: Color("DarkGreen").opacity(0.08), radius: 10, x: 0, y: 6)
        .contentShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .onTapGesture(perform: onOpenDetail)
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

            Image(systemName: symbol)
                .font(.system(size: 62, weight: .semibold))
                .foregroundColor(color.opacity(0.82))
                .shadow(color: Color("DarkGreen").opacity(0.12), radius: 5, x: 0, y: 4)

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
        .environmentObject(PlantStorageService())
        .modelContainer(for: [WishlistPlantItem.self, CollectionPlantItem.self], inMemory: true)
}
