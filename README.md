# 🌱 Pflanzbar

**Pflanzbar** identifiziert Pflanzen per Kamera, zeigt Pflege-Infos und verwaltet eine persönliche Pflanzensammlung mit Gieß-Erinnerungen.

> Praxisprojekt: Von der Idee zur iOS App  
> Internationale Medieninformatik • HTW Berlin • SoSe 2026

---

## Features

| Feature | Beschreibung |
|---------|-------------|
| 📷 **Pflanzen-Scanner** | Pflanze per Kamera fotografieren → automatische Erkennung via PlantNet |
| 🌿 **Sammlung** | Persönliche Pflanzensammlung mit Räumen, Gieß-Status und Quick Actions |
| 💧 **Gieß-Logik** | Automatisch berechnete Gieß-Intervalle basierend auf Bodenfeuchtigkeit |
| 🔔 **Push-Benachrichtigungen** | Lokale Erinnerungen wenn eine Pflanze gegossen werden muss |
| 📅 **Kalender-Sync** | Eigener "Pflanzbar 🌱" Kalender mit wiederkehrenden Gieß-Events |
| 🌐 **Übersetzung** | Wikipedia-Texte on-device von Englisch nach Deutsch (Apple Translation) |
| 📤 **Export/Import** | Sammlung als PDF oder JSON teilen und importieren |
| 🏠 **Dashboard** | Wetter, fällige Pflanzen, Gesundheits-Überblick |
| 🔍 **Entdecken** | Pflanzen-Empfehlungen, Suche, Wunschliste, Quiz, Tipps & Tricks |
| ⌚ **Widget** | iOS Widget Extension mit Gieß-Aufgaben |
| ⚡ **Action Button & Shortcuts** | Pflanzen-Scanner per Siri, Action Button oder Kontrollzentrum starten |

---

## Tech Stack

### Plattform
- **iOS 18+** (Swift 6, SwiftUI)
- **Xcode 26**
- Keine externen Dependencies — nur Apple Frameworks

### Apple Frameworks

| Framework | Verwendung |
|-----------|-----------|
| SwiftUI | Benutzeroberfläche & Navigation |
| SwiftData | Lokale Datenpersistenz (Wunschliste) |
| Translation | On-Device Übersetzung (EN → DE) |
| TipKit | Onboarding-Tipps & Hinweise |
| AVFoundation | Kamera-Zugriff & Foto-Aufnahme |
| CoreLocation | Standort für Wetterdaten |
| UserNotifications | Gieß-Erinnerungen als Push |
| PhotosUI | Foto-Picker aus Mediathek |
| EventKit | Apple Kalender Integration |
| Combine | Reaktive Events & Tab-Navigation |
| UIKit | Kamera-Picker & System-Integration |
| AppIntents | Siri Shortcuts & Action Button |
| WidgetKit | Home-Screen Widget |

### APIs

| API | Zweck | Auth |
|-----|-------|------|
| [PlantNet](https://my-api.plantnet.org) | Pflanzenerkennung per Foto | API-Key |
| [Open Plantbook](https://open.plantbook.io) | Pflegewerte (Licht, Temp, Feuchtigkeit, Erde) | OAuth2 |
| [Wikipedia (EN)](https://en.wikipedia.org) | Beschreibung & Cultivation-Text | User-Agent |
| [Open-Meteo](https://open-meteo.com) | Wetterdaten für Dashboard | Kein Key |

---

## Projektstruktur

```
PlantCare/
├── PlantCareApp.swift              – App-Entry, Splash, Quick Actions
├── MainView.swift                  – Tab-Navigation (Liquid Glass)
├── PermissionCoordinator.swift     – Permissions (Kamera, Standort, Kalender, Push)
├── Config/
│   └── APIKeys.swift               – API-Schlüssel
├── Models/
│   ├── PlantModel.swift            – Identifizierte Pflanze
│   ├── SavedPlantModel.swift       – Gespeicherte Pflanze mit Gieß-Logik
│   └── WishlistPlantItem.swift     – SwiftData Model
├── Services/
│   ├── PlantNetService.swift       – Pflanzenerkennung
│   ├── OpenPlantbookService.swift  – Pflegewerte + Cache
│   ├── WikipediaService.swift      – Beschreibung + Cultivation
│   ├── PlantStorageService.swift   – JSON-Persistenz
│   ├── WeatherService.swift        – Open-Meteo
│   ├── NotificationService.swift   – Push-Benachrichtigungen
│   ├── CalendarSyncService.swift   – Apple Kalender Sync
│   ├── PlantExportService.swift    – PDF/JSON Export
│   ├── AppShortcuts.swift          – Siri & Action Button
│   └── AppTips.swift               – TipKit
├── Views/
│   ├── HomeView.swift              – Dashboard
│   ├── ScanView.swift              – Kamera & Scan
│   ├── JungleView.swift            – Entdecken-Tab
│   ├── PlanView.swift              – Sammlung
│   ├── PlantCardView.swift         – Pflanzen-Detailkarte
│   ├── PlantDetailSheet.swift      – Detail für gespeicherte Pflanze
│   └── ...                         – Weitere Views
└── PlantCareWidgetExtension/       – Widget & Control Center
```

---

## Setup & Installation

1. Repository klonen
2. `PlantCare.xcodeproj` in Xcode öffnen
3. Team in Signing & Capabilities auswählen
4. API-Keys in `Config/APIKeys.swift` eintragen
5. Auf Gerät oder Simulator bauen (Cmd+R)

### API-Keys

Die App benötigt:
- **PlantNet API Key** → [my-api.plantnet.org](https://my-api.plantnet.org)
- **Open Plantbook Client ID + Secret** → [open.plantbook.io](https://open.plantbook.io)

---

## Design

- **Stil:** iOS 26 Liquid Glass
- **Farben:** DarkGreen, HTWGreen, HTWOrange, Sand
- **Glass-Effekt:** `.glassBox(cornerRadius:)` ViewModifier
- **Dark Mode:** Unterstützt

---

## Team

| Name | Rolle |
|------|-------|
| Alina Wallstein | Design & Konzept |
| Nele Heß | Widget & Features |
| Omid Mohammad | Lead Development |
| Vasilena Kapincheva | Content & UX |

---

## Lizenz

Uni-Projekt • HTW Berlin • Nicht zur kommerziellen Nutzung
