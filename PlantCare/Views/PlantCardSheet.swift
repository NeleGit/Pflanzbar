//
//  PlantCardSheet.swift
//  PlantCare
//
//  Created by Omid Mohammad on 22.05.26.
//

import SwiftUI

// Plant info card shown as iOS sheet after scan or search
struct PlantCardSheet: View {
    let plantName: String
    let scientificName: String
    let imageURL: String?
    let description: String
    let wikiURL: String?

    // Plantbook care values (optional)
    var minLux: Int?
    var maxLux: Int?
    var minTemp: Int?
    var maxTemp: Int?
    var minHumidity: Int?
    var maxHumidity: Int?

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Plant image (top third)
                plantImage

                // Plant name
                VStack(alignment: .leading, spacing: 4) {
                    Text(plantName)
                        .font(.system(size: 26, weight: .bold))
                        .foregroundColor(Color("DarkGreen"))
                    Text(scientificName)
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(Color("DarkGreen").opacity(0.6))
                        .italic()
                }

                // Care values from Plantbook
                if hasCareValues {
                    Divider()
                    careValuesSection
                }

                Divider()

                // About section
                VStack(alignment: .leading, spacing: 8) {
                    Text("Über die Pflanze")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(Color("DarkGreen"))

                    Text(description)
                        .font(.system(size: 14, weight: .regular))
                        .foregroundColor(Color("DarkGreen").opacity(0.75))
                        .lineSpacing(4)
                }

                // Wikipedia link
                wikiLink
            }
            .padding(24)
            .padding(.bottom, 40)
        }
        .background(BackgroundView())
        .presentationDetents([.large, .medium])
        .presentationDragIndicator(.visible)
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
        VStack(alignment: .leading, spacing: 12) {
            Text("Pflegebedürfnisse")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(Color("DarkGreen"))

            HStack(spacing: 12) {
                if let minLux = minLux, let maxLux = maxLux {
                    careCard(icon: "sun.max.fill", title: "Licht", value: "\(minLux)–\(maxLux) Lux", color: Color("HTWOrange"))
                }
                if let minTemp = minTemp, let maxTemp = maxTemp {
                    careCard(icon: "thermometer.medium", title: "Temperatur", value: "\(minTemp)–\(maxTemp)°C", color: Color("HTWBlue"))
                }
            }

            if let minHumidity = minHumidity, let maxHumidity = maxHumidity {
                HStack(spacing: 12) {
                    careCard(icon: "humidity.fill", title: "Feuchtigkeit", value: "\(minHumidity)–\(maxHumidity)%", color: Color("HTWGreen"))
                }
            }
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

    // Check if any care values are available
    private var hasCareValues: Bool {
        minLux != nil || minTemp != nil || minHumidity != nil
    }

    // Reusable care value card
    private func careCard(icon: String, title: String, value: String, color: Color) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(color)
            Text(title)
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(Color("DarkGreen").opacity(0.6))
            Text(value)
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(Color("DarkGreen"))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(color.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}

#Preview {
    PlantCardSheet(
        plantName: "Monstera",
        scientificName: "Monstera deliciosa",
        imageURL: nil,
        description: "Die Monstera ist eine tropische Kletterpflanze.",
        wikiURL: "https://de.wikipedia.org/wiki/Monstera",
        minLux: 800,
        maxLux: 15000,
        minTemp: 12,
        maxTemp: 32,
        minHumidity: 30,
        maxHumidity: 85
    )
}
