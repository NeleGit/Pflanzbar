# UML-Diagramme

## 1. Use-Case-Diagramm

```mermaid
graph LR
    subgraph Pflanzbar App
        UC1[Pflanze per Kamera scannen]
        UC2[Pflanze manuell suchen]
        UC3[Pflanze zur Sammlung hinzufügen]
        UC4[Sammlung verwalten & Räume organisieren]
        UC5[Gieß-Erinnerung erhalten]
        UC6[Pflanze gießen / düngen / abstauben]
        UC7[Wunschliste verwalten]
        UC8[Wetter & Gießhinweise anzeigen]
        UC9[Pflanzen-Quiz spielen]
        UC10[Tipps & Tricks lesen]
        UC11[Sammlung exportieren als PDF / JSON]
        UC12[Sammlung importieren aus JSON]
        UC13[Gießtermine im Apple Kalender sehen]
        UC14[Widget mit Gieß-Aufgaben nutzen]
        UC15[Scanner per Action Button / Shortcut öffnen]
        UC16[Pflanzeninfos auf Deutsch übersetzen]
        UC17[Eigenes Pflanzenfoto hinzufügen]
    end

    User((Nutzer))
    User --> UC1
    User --> UC2
    User --> UC3
    User --> UC4
    User --> UC5
    User --> UC6
    User --> UC7
    User --> UC8
    User --> UC9
    User --> UC10
    User --> UC11
    User --> UC12
    User --> UC13
    User --> UC14
    User --> UC15
    User --> UC16
    User --> UC17

    PlantNet[PlantNet API]
    Plantbook[Open Plantbook API]
    Wikipedia[Wikipedia API]
    OpenMeteo[Open-Meteo API]
    AppleCalendar[Apple Kalender]
    Translation[Apple Translation]

    UC1 --> PlantNet
    UC1 --> Plantbook
    UC1 --> Wikipedia
    UC2 --> Plantbook
    UC8 --> OpenMeteo
    UC13 --> AppleCalendar
    UC16 --> Translation
```

---

## 2. Architektur-Diagramm

```mermaid
flowchart LR
    subgraph Views["Views (SwiftUI)"]
        V1[HomeView]
        V2[ScanView]
        V3[JungleView]
        V4[PlanView]
        V5[SettingsView]
        V6[PlantCardView]
        V7[PlantDetailSheet]
    end

    subgraph Services["Services"]
        S1[PlantNetService]
        S2[OpenPlantbookService]
        S3[WikipediaService]
        S4[WeatherService]
        S5[PlantStorageService]
        S6[NotificationService]
        S7[CalendarSyncService]
        S8[PlantExportService]
    end

    subgraph Storage["Persistenz"]
        D1[(plants.json)]
        D2[(rooms.json)]
        D3[(SwiftData)]
        D4[(Fotos)]
    end

    subgraph APIs["Externe APIs"]
        A1[PlantNet]
        A2[Open Plantbook]
        A3[Wikipedia EN]
        A4[Open-Meteo]
    end

    subgraph System["Apple Frameworks"]
        F1[EventKit]
        F2[Translation]
        F3[AVFoundation]
        F4[CoreLocation]
        F5[UserNotifications]
        F6[WidgetKit]
    end

    Views --> Services
    Services --> Storage
    S1 --> A1
    S2 --> A2
    S3 --> A3
    S4 --> A4
    S5 --> D1
    S5 --> D2
    S5 --> D4
    S7 --> F1
    S6 --> F5
    V2 --> F3
    V6 --> F2
    S4 --> F4
```
```

---

## 3. Datenmodell (Klassendiagramm)

```mermaid
classDiagram
    class SavedPlantData {
        +UUID id
        +String name
        +String scientificName
        +String? nickname
        +String? room
        +String? imageURL
        +String? localImagePath
        +Int? maxLux
        +Int? maxSoilMoist
        +Int? minTemp
        +Int? maxTemp
        +Int? maxHumidity
        +Date? lastWatered
        +Int? wateringIntervalDays
        +Date? lastDusted
        +Date? lastFertilized
        +Date addedAt
        +String displayName
        +Int calculatedWateringInterval
        +Date? nextWateringDate
        +Int? daysUntilWatering
        +Bool isWateringDue
        +String wateringStatusLabel
    }

    class WishlistPlantItem {
        +String plantName
        +String scientificName
        +String? imageURL
        +Date addedAt
    }

    class PlantStorageService {
        +[SavedPlantData] plants
        +[String] rooms
        +addPlant(SavedPlantData)
        +removePlant(UUID)
        +updatePlant(SavedPlantData)
        +waterPlant(UUID)
        +dustPlant(UUID)
        +fertilizePlant(UUID)
        +importPlants(Data) Int
    }

    class CalendarSyncService {
        +syncAllPlants([SavedPlantData])
        +syncPlant(SavedPlantData)
        +removeEvent(UUID)
        -getOrCreateCalendar() EKCalendar?
        -createEvent() String?
        -updateEvent()
    }

    class PlantExportService {
        +generatePDF(SavedPlantData) Data
        +generateCollectionPDF([SavedPlantData]) Data
        +exportJSON([SavedPlantData]) Data?
    }

    PlantStorageService --> SavedPlantData : verwaltet
    PlantStorageService --> CalendarSyncService : triggert sync
    PlantStorageService --> NotificationService : plant notifications
    PlantExportService --> SavedPlantData : exportiert
```

---

## 4. Sequenzdiagramm: Pflanze scannen

```mermaid
sequenceDiagram
    participant User
    participant ScanView
    participant Camera as AVFoundation
    participant PlantNet as PlantNet API
    participant Plantbook as Open Plantbook
    participant Wiki as Wikipedia API
    participant PlantCard as PlantCardView

    User->>ScanView: Foto aufnehmen
    ScanView->>Camera: capturePhoto()
    Camera-->>ScanView: UIImage
    ScanView->>PlantNet: POST /identify (Bild)
    PlantNet-->>ScanView: scientificName, confidence, imageURL
    ScanView->>Plantbook: GET /plant/detail (scientificName)
    Plantbook-->>ScanView: Lux, Temp, Humidity, Soil
    ScanView->>Wiki: GET /search (scientificName)
    Wiki-->>ScanView: pageId
    ScanView->>Wiki: GET /query (pageId, extracts)
    Wiki-->>ScanView: description, cultivationText
    ScanView->>PlantCard: Alle Daten anzeigen
    PlantCard-->>User: Pflanzenkarte mit Infos
```

---

## 5. Sequenzdiagramm: Gießen → Kalender + Notification

```mermaid
sequenceDiagram
    participant User
    participant PlanView
    participant Storage as PlantStorageService
    participant Calendar as CalendarSyncService
    participant Notif as NotificationService
    participant Apple as Apple Kalender

    User->>PlanView: "Gießen" Button
    PlanView->>Storage: waterPlant(id)
    Storage->>Storage: lastWatered = now, savePlants()
    Storage->>Calendar: syncPlant(plant)
    Calendar->>Apple: Update Event (neues Datum)
    Storage->>Notif: scheduleWateringReminder(nextDate)
    Notif-->>User: Push am nächsten Gießtag
```
