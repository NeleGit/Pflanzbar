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

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Plant image (top third)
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
                    // Fallback if no image
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color("DarkGreen").opacity(0.1))
                        .frame(height: 200)
                        .overlay(
                            Image(systemName: "leaf.fill")
                                .font(.system(size: 60))
                                .foregroundColor(Color("HTWGreen").opacity(0.4))
                        )
                }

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

                // Divider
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
            .padding(24)
            .padding(.bottom, 40)
        }
        .background(BackgroundView())
        .presentationDetents([.large, .medium])
        .presentationDragIndicator(.visible)
    }
}

#Preview {
    PlantCardSheet(
        plantName: "Monstera",
        scientificName: "Monstera deliciosa",
        imageURL: nil,
        description: "Die Monstera ist eine tropische Kletterpflanze aus der Familie der Aronstabgewächse. Sie ist bekannt für ihre großen, löchrigen Blätter.",
        wikiURL: "https://de.wikipedia.org/wiki/Monstera"
    )
}
