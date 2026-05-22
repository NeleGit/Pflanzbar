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
    // Controls sheets
    @State private var showManualSearch: Bool = false
    @State private var showCamera: Bool = false
    @State private var showPhotoPicker: Bool = false

    // Captured/selected image
    @State private var capturedImage: UIImage?
    // Photo picker selection
    @State private var photoSelection: PhotosPickerItem?

    // PlantNet identification result
    @State private var identifiedPlant: PlantModel?
    @State private var isIdentifying: Bool = false
    @State private var errorMessage: String?

    private let plantNetService = PlantNetService()

    var body: some View {
        ZStack {
            BackgroundView()

            VStack(spacing: 20) {
                Spacer()

                // Show result if plant was identified
                if let plant = identifiedPlant {
                    identifiedCard(plant: plant)
                } else if isIdentifying {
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
        // Camera sheet
        .fullScreenCover(isPresented: $showCamera) {
            CameraView(image: $capturedImage)
                .ignoresSafeArea()
        }
        // Manual search sheet
        .sheet(isPresented: $showManualSearch) {
            ManualSearchView()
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

    // Card showing the identified plant
    private func identifiedCard(plant: PlantModel) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            // Plant image
            if let imageURL = plant.imageURL, let url = URL(string: imageURL) {
                AsyncImage(url: url) { image in
                    image
                        .resizable()
                        .scaledToFill()
                        .frame(maxWidth: .infinity, maxHeight: 180)
                        .clipped()
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                } placeholder: {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color("Sand").opacity(0.5))
                        .frame(height: 180)
                        .overlay(ProgressView())
                }
            }

            Text(plant.commonName)
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(Color("DarkGreen"))

            Text(plant.scientificName)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(Color("DarkGreen").opacity(0.6))
                .italic()

            // Confidence score
            HStack {
                Text("Sicherheit:")
                    .font(.system(size: 13))
                    .foregroundColor(Color("DarkGreen").opacity(0.6))
                Text("\(Int(plant.confidence * 100))%")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(Color("HTWGreen"))
            }

            // Reset button
            Button("Neue Suche") {
                identifiedPlant = nil
                capturedImage = nil
                errorMessage = nil
            }
            .font(.system(size: 14, weight: .semibold))
            .foregroundColor(Color("HTWGreen"))
            .padding(.top, 4)
        }
        .padding(20)
        .background(Color("Sand").opacity(0.9))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .padding(.horizontal, 24)
    }

    // Send image to PlantNet for identification
    private func identifyPlant(image: UIImage) {
        isIdentifying = true
        errorMessage = nil
        identifiedPlant = nil

        Task {
            do {
                let result = try await plantNetService.identify(image: image)
                if let plant = result {
                    identifiedPlant = plant
                } else {
                    errorMessage = "Pflanze konnte nicht erkannt werden.\nVersuche die manuelle Suche."
                }
            } catch {
                errorMessage = "Fehler: \(error.localizedDescription)\nVersuche die manuelle Suche."
            }
            isIdentifying = false
        }
    }
}

#Preview {
    ScanView()
}
