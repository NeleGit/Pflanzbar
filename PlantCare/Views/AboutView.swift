//
//  AboutView.swift
//  PlantCare
//
//  Created by Omid Mohammad on 02.07.26.
//

import SwiftUI

// About & Sources page accessible from Settings
struct AboutView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // App info header
                VStack(spacing: 8) {
                    Image(systemName: "leaf.fill")
                        .font(.system(size: 40))
                        .foregroundColor(Color("HTWGreen"))
                    Text("Pflanzbar")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(Color("DarkGreen"))
                    Text("Version 1.0.0")
                        .font(.system(size: 14))
                        .foregroundColor(Color("DarkGreen").opacity(0.5))
                }
                .frame(maxWidth: .infinity)
                .padding(.top, 10)

                // Project description
                VStack(alignment: .leading, spacing: 12) {
                    Text("Projekt")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(Color("DarkGreen").opacity(0.5))
                        .textCase(.uppercase)

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Praxisprojekt: Von der Idee zur iOS App")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(Color("DarkGreen"))
                        Text("Internationale Medieninformatik")
                            .font(.system(size: 14))
                            .foregroundColor(Color("DarkGreen").opacity(0.7))
                        Text("HTW Berlin • SoSe 2026")
                            .font(.system(size: 14))
                            .foregroundColor(Color("DarkGreen").opacity(0.5))
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .glassBox(cornerRadius: 14)
                }

                // Team
                VStack(alignment: .leading, spacing: 12) {
                    Text("Entwickelt von")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(Color("DarkGreen").opacity(0.5))
                        .textCase(.uppercase)

                    VStack(spacing: 0) {
                        teamRow(name: "Alina Wallstein")
                        Divider()
                        teamRow(name: "Nele Heß")
                        Divider()
                        teamRow(name: "Omid Mohammad")
                        Divider()
                        teamRow(name: "Vasilena Kapincheva")
                    }
                    .glassBox(cornerRadius: 14)
                }

                // Sources & APIs
                VStack(alignment: .leading, spacing: 12) {
                    Text("Quellen & APIs")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(Color("DarkGreen").opacity(0.5))
                        .textCase(.uppercase)

                    VStack(spacing: 0) {
                        sourceRow(name: "PlantNet", description: "Pflanzenerkennung via Foto", url: "https://my-api.plantnet.org")
                        Divider()
                        sourceRow(name: "Open Plantbook", description: "Pflegewerte (Licht, Temperatur, Feuchtigkeit)", url: "https://open.plantbook.io")
                        Divider()
                        sourceRow(name: "Wikipedia (EN)", description: "Pflanzenbeschreibungen & Pflege", url: "https://en.wikipedia.org")
                        Divider()
                        sourceRow(name: "Open-Meteo", description: "Wetterdaten & Regenvorhersage", url: "https://open-meteo.com")
                    }
                    .glassBox(cornerRadius: 14)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)
            .padding(.bottom, 100)
        }
        .background(Color("Sand").ignoresSafeArea())
        .navigationTitle("Über & Quellen")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Helper Views

    private func teamRow(name: String) -> some View {
        HStack {
            Image(systemName: "person.fill")
                .font(.system(size: 13))
                .foregroundColor(Color("HTWGreen"))
                .frame(width: 24)
            Text(name)
                .font(.system(size: 15))
                .foregroundColor(Color("DarkGreen"))
            Spacer()
        }
        .padding()
    }

    private func sourceRow(name: String, description: String, url: String) -> some View {
        Link(destination: URL(string: url)!) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(name)
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(Color("DarkGreen"))
                    Text(description)
                        .font(.system(size: 12))
                        .foregroundColor(Color("DarkGreen").opacity(0.5))
                }
                Spacer()
                Image(systemName: "arrow.up.right")
                    .font(.system(size: 12))
                    .foregroundColor(Color("HTWGreen"))
            }
            .padding()
        }
    }
}

#Preview {
    NavigationStack {
        AboutView()
    }
}
