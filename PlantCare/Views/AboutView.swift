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
                
                // Our mission
                VStack(alignment: .leading, spacing: 12) {
                    Text("Unsere Mission")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(Color("DarkGreen").opacity(0.5))
                        .textCase(.uppercase)

                    VStack(spacing: 0) {
                        missionRow(
                            icon: "leaf.fill",
                            title: "Pflanzenwissen für alle",
                            text: "Wir machen Pflanzenpflege verständlich, nachhaltig und übersichtlich – ganz ohne Paywall."
                        )
                        Divider()
                        missionRow(
                            icon: "camera.viewfinder",
                            title: "Pflanzen entdecken",
                            text: "Beim Spazierengehen oder Gärtnern kannst du unbekannte Pflanzen scannen und mehr über sie lernen."
                        )
                        Divider()
                        missionRow(
                            icon: "heart.fill",
                            title: "Nachhaltig pflegen",
                            text: "Wir möchten Interesse an Pflanzen stärken und Wissen vermitteln, das im Alltag wirklich hilft."
                        )
                    }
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

                // Apple Frameworks
                VStack(alignment: .leading, spacing: 12) {
                    Text("Apple Frameworks")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(Color("DarkGreen").opacity(0.5))
                        .textCase(.uppercase)

                    VStack(spacing: 0) {
                        frameworkRow(name: "SwiftUI", description: "Benutzeroberfläche & Navigation", icon: "swift")
                        Divider()
                        frameworkRow(name: "SwiftData", description: "Lokale Datenpersistenz (Wunschliste)", icon: "cylinder.split.1x2")
                        Divider()
                        frameworkRow(name: "Translation", description: "On-Device Übersetzung (EN → DE)", icon: "globe")
                        Divider()
                        frameworkRow(name: "TipKit", description: "Onboarding-Tipps & Hinweise", icon: "lightbulb")
                        Divider()
                        frameworkRow(name: "AVFoundation", description: "Kamera-Zugriff & Foto-Aufnahme", icon: "camera")
                        Divider()
                        frameworkRow(name: "CoreLocation", description: "Standort für Wetterdaten", icon: "location")
                        Divider()
                        frameworkRow(name: "UserNotifications", description: "Gieß-Erinnerungen als Push", icon: "bell")
                        Divider()
                        frameworkRow(name: "PhotosUI", description: "Foto-Picker aus Mediathek", icon: "photo")
                        Divider()
                        frameworkRow(name: "EventKit", description: "Kalender-Integration", icon: "calendar")
                        Divider()
                        frameworkRow(name: "Combine", description: "Reaktive Events & Tab-Navigation", icon: "arrow.triangle.branch")
                        Divider()
                        frameworkRow(name: "UIKit", description: "Kamera-Picker & System-Integration", icon: "iphone")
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

    private func missionRow(icon: String, title: String, text: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(Color("HTWGreen"))
                .frame(width: 26, height: 26)
                .background(Color("HTWGreen").opacity(0.12))
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(Color("DarkGreen"))

                Text(text)
                    .font(.system(size: 13))
                    .foregroundColor(Color("DarkGreen").opacity(0.64))
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 0)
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

    private func frameworkRow(name: String, description: String, icon: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundColor(Color("HTWGreen"))
                .frame(width: 24)
            VStack(alignment: .leading, spacing: 2) {
                Text(name)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(Color("DarkGreen"))
                Text(description)
                    .font(.system(size: 12))
                    .foregroundColor(Color("DarkGreen").opacity(0.5))
            }
            Spacer()
        }
        .padding()
    }
}

#Preview {
    NavigationStack {
        AboutView()
    }
}
