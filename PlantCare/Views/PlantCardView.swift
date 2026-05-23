//
//  PlantCardView.swift
//  PlantCare
//
//  Created by Omid Mohammad on 22.05.26.
//

import SwiftUI

// Plant info card as a navigable view (with back button)
struct PlantCardView: View {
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
                // Plant image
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
        .background(BackgroundView())
        .navigationTitle(plantName)
        .navigationBarTitleDisplayMode(.inline)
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
            Text("Care Needs")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(Color("DarkGreen"))

            HStack(spacing: 12) {
                if let maxLux = maxLux {
                    careCard(icon: "sun.max.fill", title: "Licht", value: lightLabel(maxLux: maxLux), color: Color("HTWOrange"))
                }
                if let minTemp = minTemp, let maxTemp = maxTemp {
                    careCard(icon: "thermometer.medium", title: "Temperatur", value: "\(minTemp)–\(maxTemp)°C", color: Color("HTWBlue"))
                }
            }

            if let minHumidity = minHumidity, let maxHumidity = maxHumidity {
                HStack(spacing: 12) {
                    careCard(icon: "humidity.fill", title: "Feuchtigkeit", value: "\(minHumidity)–\(maxHumidity)%", color: Color("HTWGreen"))
                    if let maxSoilMoist = maxSoilMoist {
                        careCard(icon: "drop.fill", title: "Gießen", value: wateringLabel(maxSoilMoist: maxSoilMoist), color: Color("HTWBlue"))
                    }
                }
            } else if let maxSoilMoist = maxSoilMoist {
                HStack(spacing: 12) {
                    careCard(icon: "drop.fill", title: "Gießen", value: wateringLabel(maxSoilMoist: maxSoilMoist), color: Color("HTWBlue"))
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
}
