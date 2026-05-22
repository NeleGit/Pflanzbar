//
//  ScanView.swift
//  PlantCare
//
//  Created by Omid Mohammad on 11.05.26.
//

import SwiftUI
import PhotosUI

// Scan screen: AI-powered plant recognition
struct ScanView: View {
    // Permission coordinator from MainView
    let permissionCoordinator: PermissionCoordinator

    // Controls sheets
    @State private var showManualSearch: Bool = false
    @State private var showCamera: Bool = false
    @State private var showPlantCard: Bool = false

    // Captured/selected image
    @State private var capturedImage: UIImage?
    // Photo picker selection
    @State private var photoSelection: PhotosPickerItem?

    // PlantNet identification result
    @State private var identifiedPlant: PlantModel?
    @State private var isIdentifying: Bool = false
    @State private var errorMessage: String?

    // Wikipedia detail for the identified plant
    @State private var wikiDetail: WikiPlantDetail?
    // Plantbook care values
    @State private var careMinLux: Int?
    @State private var careMaxLux: Int?
    @State private var careMinTemp: Int?
    @State private var careMaxTemp: Int?
    @State private var careMinHumid: Int?
    @State private var careMaxHumid: Int?

    private let plantNetService = PlantNetService()
    private let wikiService = WikipediaService()
    private let plantbookService = OpenPlantbookService()

    var body: some View {
        ZStack {
            BackgroundView()

            VStack(spacing: 20) {
                Spacer()

                // Loading state
                if isIdentifying {
                    ProgressView("Pflanze wird erkannt...")
                        .padding()
                } else if let error = errorMessage {
                    // Error state with manual search fallback
                    VStack(spacing: 12) {
                        Image(systemName: "exclamationmark.triangle")
                            .font(.system(size: 40))
                            .foregroundColor(Color("HTWOrange"))
                        Text(error)
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(Color("DarkGreen").opacity(0.7))
                            .multilineTextAlignment(.center)

                        Button("Manuelle Suche") {
                            showManualSearch = true
                            errorMessage = nil
                        }
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(Color("HTWGreen"))
                        .padding(.top, 8)
                    }
                    .padding(.horizontal, 24)
                } else {
                    // Default state: camera icon
                    Image(systemName: "camera.viewfinder")
                        .font(.system(size: 80))
                        .foregroundColor(Color("DarkGreen").opacity(0.3))
                    Text("Scanne oder wähle ein Pflanzenfoto")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(Color("DarkGreen").opacity(0.5))
                }

                Spacer()

                // Action buttons
                VStack(spacing: 12) {
                    // Camera button
                    Button {
                        permissionCoordinator.requestCameraPermissionIfNeeded()
                        showCamera = true
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: "camera.fill")
                            Text("Foto aufnehmen")
                        }
                        .font(.system(size: 17, weight: .bold))
                        .foregroundColor(Color("Sand"))
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color("HTWGreen"))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }

                    // Gallery button
                    PhotosPicker(selection: $photoSelection, matching: .images) {
                        HStack(spacing: 10) {
                            Image(systemName: "photo.on.rectangle")
                            Text("Aus Galerie wählen")
                        }
                        .font(.system(size: 17, weight: .bold))
                        .foregroundColor(Color("Sand"))
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color("DarkGreen"))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }

                    // Manual search button
                    Button {
                        showManualSearch = true
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: "magnifyingglass")
                            Text("Pflanze eintippen")
                        }
                        .font(.system(size: 17, weight: .bold))
                        .foregroundColor(Color("DarkGreen"))
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color("DarkGreen").opacity(0.1))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 100)
            }
        }
        // Camera full screen
        .fullScreenCover(isPresented: $showCamera) {
            CameraView(image: $capturedImage)
                .ignoresSafeArea()
        }
        // Manual search sheet
        .sheet(isPresented: $showManualSearch) {
            ManualSearchView()
        }
        // Plant card sheet (opens after successful scan)
        .sheet(isPresented: $showPlantCard) {
            plantCardContent
        }
        // Handle camera photo
        .onChange(of: capturedImage) { _, newImage in
            if let image = newImage {
                identifyPlant(image: image)
            }
        }
        // Handle gallery photo
        .onChange(of: photoSelection) { _, newItem in
            Task {
                if let data = try? await newItem?.loadTransferable(type: Data.self),
                   let image = UIImage(data: data) {
                    capturedImage = image
                    identifyPlant(image: image)
                }
            }
        }
    }

    // Extracted sheet content to help the compiler with type-checking
    @ViewBuilder
    private var plantCardContent: some View {
        if let plant = identifiedPlant {
            let wikiLink = "https://en.wikipedia.org/wiki/\(plant.scientificName.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? plant.scientificName)"
            PlantCardSheet(
                plantName: plant.commonName,
                scientificName: plant.scientificName,
                imageURL: plant.imageURL,
                description: wikiDetail?.extract ?? "Lade Informationen...",
                wikiURL: wikiLink,
                minLux: careMinLux,
                maxLux: careMaxLux,
                minTemp: careMinTemp,
                maxTemp: careMaxTemp,
                minHumidity: careMinHumid,
                maxHumidity: careMaxHumid
            )
        }
    }

    // Send image to PlantNet, then fetch Wikipedia + Plantbook info, then show sheet
    private func identifyPlant(image: UIImage) {
        isIdentifying = true
        errorMessage = nil
        identifiedPlant = nil
        wikiDetail = nil
        careMinLux = nil
        careMaxLux = nil
        careMinTemp = nil
        careMaxTemp = nil
        careMinHumid = nil
        careMaxHumid = nil

        Task {
            do {
                let result = try await plantNetService.identify(image: image)
                if let plant = result {
                    identifiedPlant = plant

                    // Fetch Wikipedia description
                    let searchResults = try? await wikiService.search(query: plant.scientificName)
                    if let firstResult = searchResults?.first {
                        wikiDetail = try? await wikiService.getDetail(pageId: firstResult.pageId)
                    }

                    // Fetch Plantbook care values
                    let plantbookResults = try? await plantbookService.search(query: plant.scientificName)
                    if let firstPB = plantbookResults?.first {
                        let care = try? await plantbookService.getDetail(pid: firstPB.pid)
                        if let care = care {
                            careMinLux = care.minLux
                            careMaxLux = care.maxLux
                            careMinTemp = care.minTemp
                            careMaxTemp = care.maxTemp
                            careMinHumid = care.minHumid
                            careMaxHumid = care.maxHumid
                        }
                    }

                    // Open the plant card sheet
                    showPlantCard = true
                } else {
                    errorMessage = "Pflanze konnte nicht erkannt werden.\nVersuche die manuelle Suche."
                }
            } catch {
                errorMessage = "Fehler: \(error.localizedDescription)\nVersuche die manuelle Suche."
            }
            isIdentifying = false
            capturedImage = nil
        }
    }
}

#Preview {
    ScanView(permissionCoordinator: PermissionCoordinator())
}
