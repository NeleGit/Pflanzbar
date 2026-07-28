# API-Recherche & Evaluierung

## Getestete APIs

### 1. Perenual API ❌
- **URL:** https://perenual.com/docs/api
- **Auth:** API-Key (kostenlos)
- **Ergebnis:** Free-Tier liefert bei IDs > 3000 nur "Upgrade Plans To Premium..." statt echter Daten. Bilder sind Platzhalter. `description` ist null.
- **Fazit:** Nicht geeignet für Pflege-Texte im Free-Tier

### 2. Trefle.io API ❌
- **URL:** https://trefle.io
- **Auth:** API-Key (kostenlos)
- **Ergebnis:** Gut für Taxonomie und Bilder, aber Pflege-Felder (`growth.light`, `growth.atmospheric_humidity`) sind bei den meisten Pflanzen `null`.
- **Fazit:** Gut für Taxonomie, aber keine Pflege-Texte

### 3. Wikipedia API (MediaWiki) ✅
- **URL:** https://en.wikipedia.org/w/api.php
- **Auth:** Kein Key (User-Agent Header nötig)
- **Ergebnis:** Englische Wikipedia hat bei 8/8 getesteten Pflanzen einen "Cultivation"-Abschnitt mit Pflege-Infos. Deutsche Wikipedia nur bei 2/8.
- **Fazit:** Beste Quelle für Pflege-Texte — englische Wikipedia verwenden

### 4. PlantNet ✅ (im Einsatz)
- **URL:** https://my-api.plantnet.org
- **Auth:** API-Key
- **Verwendung:** Pflanzenerkennung per Foto (Multipart POST)
- **Liefert:** scientificName, commonNames, family, confidence, imageURL

### 5. Open Plantbook ✅ (im Einsatz)
- **URL:** https://open.plantbook.io
- **Auth:** OAuth2 Client Credentials
- **Verwendung:** Pflegewerte (min/max für Lux, Temp, Humidity, Soil Moisture, Soil EC)
- **Besonderheiten:** Rate-Limiting (429) mit Retry-After, App nutzt Actor-basierten Cache

### 6. Open-Meteo ✅ (im Einsatz)
- **URL:** https://open-meteo.com
- **Auth:** Kein Key
- **Verwendung:** Wetterdaten für Home-Dashboard

---

## Sprachvergleich: Wikipedia Deutsch vs. Englisch

| Pflanze | Deutsch | Englisch |
|---|---|---|
| Monstera deliciosa | ❌ | ✅ Cultivation + Indoor cultivation |
| Aloe vera | ❌ | ✅ Cultivation |
| Ficus elastica | ❌ | ✅ Cultivation and uses |
| Sansevieria trifasciata | ❌ | ✅ Cultivation and uses |
| Epipremnum aureum | ✅ | ✅ Cultivation and uses |
| Spathiphyllum | ❌ | ✅ Cultivation and uses |
| Chlorophytum comosum | ❌ | ✅ Cultivation |
| Dracaena marginata | ✅ | ✅ Cultivation and uses |
| Zamioculcas zamiifolia | ❌ | ✅ Cultivation |

**Ergebnis:** Englisch 8/8 ✅ | Deutsch 2/8 ✅

→ App nutzt englische Wikipedia + On-Device-Übersetzung (Apple Translation Framework)

---

## API-Architektur in der App

```
User fotografiert Pflanze
        │
        ▼
   PlantNet API ──→ scientificName, confidence, imageURL
        │
        ▼
  Open Plantbook ──→ Pflegewerte (Lux, Temp, Humidity, Soil)
        │
        ▼
   Wikipedia (EN) ──→ Beschreibung + Cultivation-Text
        │
        ▼
  Translation API ──→ On-Device EN → DE Übersetzung
```

### Caching-Strategie (Open Plantbook)
- **Token:** bis Expiry - 60s
- **Search-Ergebnisse:** 30 Minuten
- **Detail-Daten:** 24 Stunden
- **Rate-Limit:** 429 → blockiert bis Retry-After

---

## Aktuell genutzte APIs

| API | Zweck | Auth | Status |
|-----|-------|------|--------|
| PlantNet | Pflanzenerkennung per Foto | API-Key | ✅ Aktiv |
| Open Plantbook | Pflegewerte (Licht, Temp, Humidity, Soil) | OAuth2 | ✅ Aktiv |
| Wikipedia (EN) | Beschreibung + Cultivation-Text | User-Agent | ✅ Aktiv |
| Open-Meteo | Wetterdaten für Dashboard | Kein Key | ✅ Aktiv |

---

## Apple Frameworks im Einsatz

| Framework | Verwendung |
|-----------|-----------|
| SwiftUI | Benutzeroberfläche & Navigation (iOS 26 Liquid Glass) |
| SwiftData | Lokale Datenpersistenz (Wunschliste) |
| Translation | On-Device Übersetzung EN → DE |
| TipKit | Onboarding-Tipps & kontextuelle Hinweise |
| AVFoundation | Kamera-Zugriff, Foto-Aufnahme, Flash-Toggle |
| CoreLocation | Standort für Wetter + Reverse Geocoding |
| UserNotifications | Lokale Gieß-Erinnerungen |
| PhotosUI | Foto-Picker aus Mediathek |
| EventKit | Apple Kalender Integration (Pflanzbar 🌱 Kalender) |
| Combine | Reaktive Events & Cross-View-Kommunikation |
| UIKit | Kamera-Picker, Share-Sheet, PDF-Rendering |
| AppIntents | Siri Shortcuts, Action Button, Control Center |
| WidgetKit | Home-Screen Widget mit Gieß-Aufgaben |
| PDFKit | PDF-Export der Pflanzensammlung |
