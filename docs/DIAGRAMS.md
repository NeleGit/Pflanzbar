# UML-Diagramme

## 1. Use-Case-Diagramm

```mermaid
graph LR
    subgraph Pflanzbar App
        UC1[Pflanze scannen]
        UC2[Pflanze manuell suchen]
        UC3[Pflanze zur Sammlung hinzufügen]
        UC4[Sammlung verwalten]
        UC5[Gieß-Erinnerung erhalten]
        UC6[Pflanze gießen/düngen/abstauben]
        UC7[Wunschliste verwalten]
        UC8[Wetter anzeigen]
        UC9[Pflanzen-Quiz spielen]
        UC10[Tipps & Tricks lesen]
        UC11[Sammlung exportieren]
        UC12[Sammlung importieren]
        UC13[Kalender synchronisieren]
        UC14[Widget nutzen]
        UC15[Action Button / Shortcuts]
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

    PlantNet[PlantNet API]
    Plantbook[Open Plantbook API]
    Wikipedia[Wikipedia API]
    OpenMeteo[Open-Meteo API]
    AppleCalendar[Apple Kalender]

    UC1 --> PlantNet
    UC2 --> Plantbook
    UC3 --> Plantbook
    UC3 --> Wikipedia
    UC8 --> OpenMeteo
    UC13 --> AppleCalendar
```

---

## 2. Architektur-Diagramm

```mermaid
graph TB
    subgraph Presentation Layer
        HomeView[HomeView]
        ScanView[ScanView]
        JungleView[JungleView / Entdecken]
        PlanView[PlanView / Sammlung]
        SettingsView[SettingsView]
        PlantCardView[PlantCardView]
        PlantDetailSheet[PlantDetailSheet]
    end

    subgraph Service Layer
        PlantNetService[PlantNetService]
        PlantbookService[OpenPlantbookService]
        WikiService[WikipediaService]
        WeatherService[WeatherService]
        StorageService[PlantStorageService]
        NotificationService[NotificationService]
        CalendarService[CalendarSyncService]
        ExportService[PlantExportService]
        LocationManager[HomeLocationManager]
    end

    subgraph Data Layer
        JSON[(plants.json / rooms.json)]
        SwiftData[(SwiftData - Wunschliste)]
        UserDefaults[(UserDefaults - Settings)]
        Photos[(Documents - Fotos)]
    end

    subgraph External APIs
        PlantNet[PlantNet API]
        Plantbook[Open Plantbook API]
        Wikipedia[Wikipedia EN]
        OpenMeteo[Open-Meteo API]
    end

    subgraph Apple Frameworks
        EventKit[EventKit - Kalender]
        Translation[Translation - Übersetzung]
        AVFoundation[AVFoundation - Kamera]
        CoreLocation[CoreLocation - Standort]
        UserNotifications[UserNotifications - Push]
        TipKit[TipKit - Onboarding]
        WidgetKit[WidgetKit - Widget]
    end

    HomeView --> WeatherService
    HomeView --> StorageService
    ScanView --> PlantNetService
    ScanView --> AVFoundation
    PlantCardView --> PlantbookService
    PlantCardView --> WikiService
    PlantCardView --> Translation
    PlanView --> StorageService
    PlanView --> ExportService
    PlantDetailSheet --> StorageService
    PlantDetailSheet --> CalendarService
    SettingsView --> StorageService

    PlantNetService --> PlantNet
    PlantbookService --> Plantbook
    WikiService --> Wikipedia
    WeatherService --> OpenMeteo
    LocationManager --> CoreLocation

    StorageService --> JSON
    StorageService --> Photos
    StorageService --> CalendarService
    StorageService --> NotificationService
    CalendarService --> EventKit
    NotificationService --> UserNotifications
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
