# Features & Architektur

## Pflanzen-Scanner

Die App nutzt die PlantNet API zur Pflanzenerkennung. Der User fotografiert eine Pflanze, das Bild wird als Multipart-POST an PlantNet gesendet, und die Antwort enthält den wissenschaftlichen Namen, Confidence-Score, Familie und Bild-URL.

**Flow:** Kamera → Foto → PlantNet API → PlantCardView → Optional zur Sammlung hinzufügen

---

## Sammlung & Gieß-Logik

Pflanzen werden als JSON im Documents-Verzeichnis gespeichert (`plants.json`). Jede Pflanze hat:
- Gieß-Intervall (berechnet aus Bodenfeuchtigkeit oder manuell)
- Letztes Gießdatum
- Nächstes Gießdatum (berechnet)
- Status: Überfällig / Heute fällig / In X Tagen

**Gieß-Intervall-Berechnung:**
| maxSoilMoist | Intervall |
|-------------|-----------|
| 0–19 | 14 Tage (Sukkulenten) |
| 20–39 | 7 Tage |
| 40–59 | 5 Tage |
| 60+ | 3 Tage (Tropische) |

---

## Apple Kalender Integration

Ein eigener Kalender "Pflanzbar 🌱" wird via EventKit erstellt. Pro Pflanze gibt es ein wiederkehrendes Ganztages-Event:
- Titel: "💧 [Name] gießen"
- Wiederholung: alle X Tage (basierend auf Intervall)
- Nach dem Gießen verschiebt sich der nächste Termin automatisch
- Beim Löschen einer Pflanze wird das Event entfernt

**Voraussetzung:** Full Calendar Access (EventKit)

---

## Push-Benachrichtigungen

Lokale Notifications werden nach jedem Gießen neu geplant. Standard-Uhrzeit ist einstellbar in den Settings. Benachrichtigung enthält Pflanzenname und Raum.

---

## Übersetzung (Translation Framework)

Wikipedia-Texte werden auf Englisch geladen (bessere Abdeckung) und on-device ins Deutsche übersetzt. User kann per Button zwischen Original und Übersetzung wechseln. Funktioniert offline nach einmaligem Sprachpaket-Download.

---

## Export & Import

**Export:**
- PDF: Schöne Pflanzenkarte mit Pflegeinfos (einzeln oder gesamte Sammlung)
- JSON: Rohdaten zum Übertragen an andere App-User

**Import:**
- JSON-Datei auswählen → Pflanzen werden importiert
- Duplikate werden übersprungen (gleicher Name + Raum)
- Neue Räume werden automatisch angelegt

---

## Widget Extension

iOS Widget das fällige Gieß-Aufgaben anzeigt. Nutzt App Groups für den Datenaustausch mit der Haupt-App.

**Voraussetzung:** Apple Developer Account (für App Groups auf echtem Gerät)

---

## App Shortcuts & Action Button

Registrierte Shortcuts:
- "Pflanze scannen" — öffnet Scanner
- "Sammlung öffnen" — öffnet Sammlung

Nutzbar über:
- iPhone Action Button (Einstellungen → Action Button → Shortcut)
- Siri ("Scanne eine Pflanze mit Pflanzbar")
- Shortcuts-App

---

## Control Center (iOS 18+)

Ein "Pflanze scannen" Button kann dem Kontrollzentrum hinzugefügt werden. Lebt in der Widget Extension als `ControlWidget`.

---

## Wetter-Integration

Open-Meteo API liefert aktuelle Wetterdaten für die Home-Seite. Standort via CoreLocation. Fallback auf Berlin wenn Location denied.

---

## Datenpersistenz

| Daten | Speicherort |
|-------|-------------|
| Pflanzensammlung | JSON (Documents/plants.json) |
| Räume | JSON (Documents/rooms.json) |
| Wunschliste | SwiftData (WishlistPlantItem) |
| User-Fotos | JPEG (Documents/{UUID}.jpg) |
| Kalender-Mapping | UserDefaults |
| API-Token Cache | Actor-basiert (In-Memory) |

---

## Navigation

- Tab-Bar: Home, Entdecken, Scan, Sammlung, Settings
- Cross-Tab: Via NotificationCenter (.switchToTab)
- Deep Links: `plantcare://scan`, `plantcare://collection`
- Quick Actions (3D Touch): "Pflanze scannen", "Sammlung"

---

## Open Plantbook Cache

Actor-basierter Cache:
- Token: bis Expiry - 60s
- Suche: 30 Minuten
- Details: 24 Stunden
- Rate-Limit: 429 → blockiert bis Retry-After abgelaufen
