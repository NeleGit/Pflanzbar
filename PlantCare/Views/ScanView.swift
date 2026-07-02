//
//  ScanView.swift
//  PlantCare
//
//  Created by Omid Mohammad on 11.05.26.
//

import SwiftUI
import PhotosUI
import AVFoundation
import TipKit

// Scan screen: Live camera with capture, gallery, and manual search
struct ScanView: View {
    let permissionCoordinator: PermissionCoordinator
    private let scanTip = ScanTip()

    // Camera manager for live preview and photo capture
    @StateObject private var cameraManager = CameraManager()

    // Controls sheets
    @State private var showManualSearch: Bool = false
    @State private var showPlantCard: Bool = false
    @State private var isFlashOn: Bool = false

    // Photo picker selection
    @State private var photoSelection: PhotosPickerItem?

    // Captured image
    @State private var capturedImage: UIImage?
    // Freeze camera after capture
    @State private var isFrozen: Bool = false

    // PlantNet identification
    @State private var identifiedPlant: PlantModel?
    @State private var isIdentifying: Bool = false
    @State private var errorMessage: String?
    @State private var showErrorAlert: Bool = false

    // Wikipedia + Plantbook data for the card
    @State private var wikiDetail: WikiPlantDetail?
    @State private var careMinLux: Int?
    @State private var careMaxLux: Int?
    @State private var careMinTemp: Int?
    @State private var careMaxTemp: Int?
    @State private var careMinHumid: Int?
    @State private var careMaxHumid: Int?
    @State private var careMaxSoilMoist: Int?
    @State private var careMinSoilEc: Int?
    @State private var careMaxSoilEc: Int?

    // Camera permission state
    @State private var cameraPermissionDenied: Bool = false

    private let plantNetService = PlantNetService()
    private let wikiService = WikipediaService()
    private let plantbookService = OpenPlantbookService()

    var body: some View {
        ZStack {
            if cameraPermissionDenied {
                // Camera denied: show fallback UI
                BackgroundView()

                VStack(spacing: 20) {
                    Spacer()

                    Image(systemName: "camera.fill")
                        .font(.system(size: 50))
                        .foregroundColor(Color("DarkGreen").opacity(0.4))

                    Text("Kamera-Zugriff nicht erlaubt")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(Color("DarkGreen"))

                    Text("Aktiviere den Kamera-Zugriff in den iPhone-Einstellungen, um Pflanzen zu scannen.")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(Color("DarkGreen").opacity(0.6))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)

                    // Link to settings
                    Button("Einstellungen öffnen") {
                        if let url = URL(string: UIApplication.openSettingsURLString) {
                            UIApplication.shared.open(url)
                        }
                    }
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(Color("HTWGreen"))

                    Spacer()

                    // Manual search + Gallery still available
                    VStack(spacing: 12) {
                        PhotosPicker(selection: $photoSelection, matching: .images) {
                            HStack(spacing: 8) {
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

                        Button {
                            showManualSearch = true
                        } label: {
                            HStack(spacing: 8) {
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
            } else {
                // Camera allowed: show live preview or frozen image
                if isFrozen, let image = capturedImage {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .ignoresSafeArea()
                } else {
                    CameraPreviewView(session: cameraManager.session, cameraManager: cameraManager)
                        .ignoresSafeArea()
                }

            // Dark overlay for better button visibility (allows touches through)
            Color.black.opacity(0.3)
                .ignoresSafeArea()
                .allowsHitTesting(false)

            // Flash toggle button (top-right)
            VStack {
                HStack {
                    Spacer()
                    Button {
                        isFlashOn.toggle()
                        toggleFlash()
                    } label: {
                        Image(systemName: isFlashOn ? "bolt.fill" : "bolt.slash.fill")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(isFlashOn ? .yellow : .white)
                            .frame(width: 40, height: 40)
                            .background(Color.white.opacity(isFlashOn ? 0.25 : 0.12))
                            .clipShape(Circle())
                    }
                    .padding(.trailing, 20)
                    .padding(.top, 10)
                }
                Spacer()
            }

            // Content overlay
            VStack {
                Spacer()

                // Loading / Error state
                if isIdentifying {
                    ProgressView("Pflanze wird erkannt...")
                        .tint(.white)
                        .foregroundColor(.white)
                        .padding()
                        .background(Color.black.opacity(0.6))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                } else {
                    // Default state: no error
                }

                Spacer()

                // Bottom action buttons
                VStack(spacing: 14) {
                    // Capture button (big circle)
                    Button {
                        cameraManager.capturePhoto { image in
                            if let image = image {
                                capturedImage = image
                                isFrozen = true
                                cameraManager.stop()
                                identifyPlant(image: image)
                            }
                        }
                    } label: {
                        Circle()
                            .fill(Color.white)
                            .frame(width: 72, height: 72)
                            .overlay(
                                Circle()
                                    .stroke(Color.white.opacity(0.5), lineWidth: 4)
                                    .frame(width: 82, height: 82)
                            )
                    }
                    .popoverTip(scanTip)

                    // Gallery + Manual search row
                    HStack(spacing: 16) {
                        // Gallery button
                        PhotosPicker(selection: $photoSelection, matching: .images) {
                            HStack(spacing: 8) {
                                Image(systemName: "photo.on.rectangle")
                                Text("Galerie")
                            }
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 12)
                            .background(Color.white.opacity(0.2))
                            .clipShape(Capsule())
                        }

                        // Manual search button
                        Button {
                            cameraManager.stop()
                            showManualSearch = true
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: "magnifyingglass")
                                Text("Eintippen")
                            }
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 12)
                            .background(Color.white.opacity(0.2))
                            .clipShape(Capsule())
                        }
                    }

                    // DEBUG: Quick test buttons
                    HStack(spacing: 10) {
                        Button("🌿 Monstera") {
                            loadTestMonstera()
                        }
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(Color.white.opacity(0.2))
                        .clipShape(Capsule())

                        Button("🌵 Aloe") {
                            loadTestAloe()
                        }
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(Color.white.opacity(0.2))
                        .clipShape(Capsule())
                    }
                }
                .padding(.bottom, 40)
            }
            } // end else (camera allowed)
        }
        .tint(.red)
        .onAppear {
            checkCameraPermission()
            cameraManager.start()
        }
        .onReceive(NotificationCenter.default.publisher(for: .openManualSearch)) { _ in
            showManualSearch = true
        }
        .onReceive(NotificationCenter.default.publisher(for: .dismissAllSheets)) { _ in
            showPlantCard = false
            showManualSearch = false
        }
        .onDisappear {
            cameraManager.stop()
        }
        // Manual search sheet
        .sheet(isPresented: $showManualSearch, onDismiss: {
            cameraManager.start()
        }) {
            ManualSearchView()
        }
        // Error alert when plant not recognized
        .alert("Pflanze nicht erkannt", isPresented: $showErrorAlert) {
            Button("Erneut versuchen", role: .cancel) {
                isFrozen = false
                capturedImage = nil
                cameraManager.start()
            }
            Button("Manuelle Suche") {
                showManualSearch = true
            }
        } message: {
            Text(errorMessage ?? "Versuche es erneut oder nutze die manuelle Suche.")
        }
        // Plant card sheet
        .sheet(isPresented: $showPlantCard, onDismiss: {
            isFrozen = false
            capturedImage = nil
            cameraManager.start()
        }) {
            NavigationStack {
                plantCardContent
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

    // Extracted sheet content for compiler performance
    @ViewBuilder
    private var plantCardContent: some View {
        if let plant = identifiedPlant {
            let wikiLink = "https://en.wikipedia.org/wiki/\(plant.scientificName.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? plant.scientificName)"
            PlantCardView(
                plantName: plant.commonName,
                scientificName: plant.scientificName,
                imageURL: plant.imageURL,
                description: wikiDetail?.extract ?? "Keine Beschreibung verfügbar.",
                cultivationText: wikiDetail?.cultivationText,
                wikiURL: wikiLink,
                minLux: careMinLux,
                maxLux: careMaxLux,
                minTemp: careMinTemp,
                maxTemp: careMaxTemp,
                minHumidity: careMinHumid,
                maxHumidity: careMaxHumid,
                maxSoilMoist: careMaxSoilMoist,
                confidence: plant.confidence,
                family: plant.family,
                commonNames: plant.commonNames,
                minSoilEc: careMinSoilEc,
                maxSoilEc: careMaxSoilEc
            )
        }
    }

    // Check if camera permission is denied
    private func checkCameraPermission() {
        let status = AVCaptureDevice.authorizationStatus(for: .video)
        cameraPermissionDenied = (status == .denied || status == .restricted)
    }

    // Toggle flash/torch on the camera
    private func toggleFlash() {
        guard let device = AVCaptureDevice.default(for: .video), device.hasTorch else { return }
        try? device.lockForConfiguration()
        device.torchMode = isFlashOn ? .on : .off
        device.unlockForConfiguration()
    }

    // ⚠️ DEBUG ONLY – Remove before release!
    private func loadTestMonstera() {
        identifiedPlant = PlantModel(
            scientificName: "Monstera deliciosa",
            commonName: "Monstera",
            commonNames: ["Monstera", "Fensterblatt", "Swiss Cheese Plant"],
            family: "Araceae",
            confidence: 0.95,
            imageURL: "https://opb-img.plantbook.io/monstera%20deliciosa.jpg"
        )
        careMinLux = 800
        careMaxLux = 15000
        careMinTemp = 12
        careMaxTemp = 32
        careMinHumid = 30
        careMaxHumid = 85
        careMaxSoilMoist = 45
        showPlantCard = true
        cameraManager.stop()
        Task {
            let wiki = WikipediaService()
            if let results = try? await wiki.search(query: "Monsterax deliciosa"),
               let first = results.first {
                let detail: WikiPlantDetail? = try? await wiki.getDetail(pageId: first.pageId)
                await MainActor.run { wikiDetail = detail }
            }
        }
    }

    // ⚠️ DEBUG ONLY – Remove before release!
    private func loadTestAloe() {
        identifiedPlant = PlantModel(
            scientificName: "Aloe vera",
            commonName: "Aloe Vera",
            commonNames: ["Aloe Vera", "Echte Aloe", "Wüstenlilie"],
            family: "Asphodelaceae",
            confidence: 0.88,
            imageURL: "https://opb-img.plantbook.io/aloe%20vera.jpg"
        )
        careMinLux = 2500
        careMaxLux = 25000
        careMinTemp = 10
        careMaxTemp = 35
        careMinHumid = 20
        careMaxHumid = 40
        careMaxSoilMoist = 20
        showPlantCard = true
        cameraManager.stop()
        Task {
            let wiki = WikipediaService()
            if let results = try? await wiki.search(query: "Aloe vera"),
               let first = results.first {
                let detail: WikiPlantDetail? = try? await wiki.getDetail(pageId: first.pageId)
                await MainActor.run { wikiDetail = detail }
            }
        }
    }

    // Identify plant via PlantNet + fetch Wikipedia + Plantbook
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
        careMaxSoilMoist = nil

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
                            careMaxSoilMoist = care.maxSoil
                            careMinSoilEc = care.minSoilEc
                            careMaxSoilEc = care.maxSoilEc
                        }
                    }

                    showPlantCard = true
                    cameraManager.stop()
                } else {
                    errorMessage = "Die Pflanze konnte nicht identifiziert werden."
                    showErrorAlert = true
                }
            } catch {
                errorMessage = "Fehler bei der Verbindung zum Server."
                showErrorAlert = true
            }
            isIdentifying = false
        }
    }
}

#Preview {
    ScanView(permissionCoordinator: PermissionCoordinator())
}
