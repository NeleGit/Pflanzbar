# Feature Backlog

> Alle User Stories und Features des Projekts Pflanzbar — Stand: Juli 2026

---

## Status-Übersicht

| Status | Anzahl |
|--------|--------|
| ✅ Done | 45 |

---

## Features

### F000: Xcode Grundgerüst ✅
Xcode-Projekt erstellt, SwiftData-Models definiert, Tab-Navigation implementiert, grundlegende Views angelegt.

### F001: Pflanze speichern (Spitzname & Raum) ✅
Nach dem Scan: Button "Zur Sammlung hinzufügen" → Formular mit Spitzname + Raum → JSON-Persistenz.

### F002: App-Start & Lade-Animation ✅
Splash Screen mit Pflanzbar-Logo, automatisch weiter nach 2-3 Sekunden. Light/Dark Mode unterstützt.

### F003: App-Intro & Berechtigungen ✅
Onboarding beim ersten Start: Willkommen → Scan-Tipps → Berechtigungen erlauben (Kamera, Notifications, Location, Kalender).

### F004: App Logo Design & Xcode Integration ✅
Monstera-Blatt Icon in HTW Green, Light/Dark Variante, 1024x1024 PNG im Assets Catalog.

### F005: Übersicht der eigenen Pflanzen ✅
Pflanzen nach Räumen gruppiert, Foto + Name + Gieß-Status. Empty State mit Anleitung. Drag & Drop Sortierung. 3-Punkte-Menü pro Pflanze (Verschieben, Löschen).

### F006: Kamera-Scan mit integrierter Text-Suche ✅
Live-Kamera, Foto aufnehmen → PlantNet → Ergebnis. Manuelle Suche als Alternative bei fehlgeschlagener Erkennung.

### F007: Pflanzen-Karte (Detail-Ansicht nach Scan) ✅
iOS-Sheet mit Bild, Name, Confidence Score, Pflege-Indikatoren (Licht, Wasser, Temp, Feuchtigkeit, Dünger), About-Section (Wikipedia), Cultivation-Section, Wiki-Link. Buttons: Sammlung + Wunschliste.

### F008: Pflanze zum Gießkalender hinzufügen ✅
Individuelles Gießintervall pro Pflanze (automatisch berechnet oder manuell). Standardintervall basierend auf Bodenfeuchtigkeit.

### F009: Gießtermine im Kalender anzeigen ✅
Apple Kalender "Pflanzbar 🌱" mit wiederkehrenden Events pro Pflanze. Automatische Aktualisierung nach dem Gießen.

### F010: Erinnerung zum Gießen erhalten ✅
Lokale Push-Benachrichtigung am fälligen Tag. Enthält Pflanzenname + Raum. Uhrzeit individuell einstellbar.

### F011: Gießaufgabe als erledigt markieren ✅
Button "Gießen" setzt lastWatered, berechnet nächsten Termin automatisch, aktualisiert Kalender + Notifications.

### F012: Wetterabhängige Gießhinweise ✅
Open-Meteo API: Temperatur + Wetterbedingung auf Home-Screen. Regenwarnung: "Heute eventuell nicht gießen". Standort via CoreLocation + Reverse Geocoding.

### F013: Hauptnavigation via Tab-Bar ✅
5 Tabs: Home, Entdecken, Scan (zentral), Sammlung, Settings. iOS 26 Liquid Glass Design.

### F014: Fehlerbehandlung & Empty States ✅
Leere Sammlung: Hilfetext + Scanner-Button. Kein Internet: Fehlermeldung. Kamera denied: Link zu Systemeinstellungen.

### F015: Suchfunktion (Manuelle Eingabe) ✅
Lupen-Icon im Scanner. Suchfeld mit Live-Vorschlägen aus Plantbook API. Ergebnis öffnet PlantCardView.

### F016: Wunschliste ✅
Herz-Button auf Pflanzenkarte. SwiftData-Persistenz. Eigener Tab in "Entdecken". Pflanzen löschbar oder zur Sammlung verschiebbar.

### F017: App-Einstellungen (Settings) ✅
Notifications Toggle + Uhrzeit. Dark Mode automatisch (Systemeinstellung). About-Seite. Debug-Section (Dev Only).

### F018: Räume erstellen & verwalten ✅
Plus-Button → Raumname eingeben. Räume als Filter in Sammlung. Beim Speichern im Dropdown wählbar. Leere Räume löschbar.

### F018b: Widget ✅
Gieß-Aufgaben als Todo-Liste im Widget. Kleines + mittleres Format. Benötigt App Group (Developer Account).

### F019: Berechtigung ✅
Erklärungs-Seite für Berechtigungen beim ersten Start. Button löst Systemdialoge aus.

### F020: Datenübertragung ✅
PDF-Export (einzeln + Sammlung). JSON-Export für App-zu-App Transfer. Share-Sheet (AirDrop, Mail, Nachrichten). JSON-Import mit Duplikat-Erkennung.

### F021: Gruppenretrospektive ✅
Meeting geplant, Learnings dokumentiert, Präsentation vorbereitet.

### F022: Nachhaltigkeit Recherche ✅

### F023: Confidence Score Anzeige ✅
Prozent nach Scan. Farbcodierung: 🟢 ≥70%, 🟠 40-69%, 🔴 <40%.

### F024: Gieß-Logik & dynamische Home-Anzeige ✅
Automatisch berechnetes Intervall. "Heute fällig" + "Demnächst" Sections. Rote Markierung bei Überfälligen. Echtzeit-Metriken.

### F025: Pflanzen-Detailseite (PlantDetailSheet) ✅
Sheet mit Bild, Name, Raum, Scan-Datum. Steckbrief editierbar. Gieß/Düngen/Abstauben Buttons. Pflanzenkarte öffnen.

### F026: Eigenes Pflanzenfoto hinzufügen ✅
Kamera oder Mediathek. JPEG lokal gespeichert. Priorität: Lokal > API > Placeholder. Entfernbar.

### F027: Pflanze manuell hinzufügen (ohne Scan) ✅
Formular: Name, Botanischer Name, Spitzname, Standort, Gießintervall, Topf, Notizen. Foto optional.

### F028: TipKit Onboarding ✅
Kontextuelle Tips: Home, Scan, Sammlung. Erscheinen einmal. Zurücksetzbar via Debug.

### F029: About & Quellen-Seite ✅
Team, Projektinfo, API-Quellen mit Links, Apple Frameworks Liste.

### F030: Quick Actions (Home Screen Long Press) ✅
"Pflanze scannen", "Sammlung" als 3D Touch Shortcuts.

### F031: Kamera-Blitz ✅
Toggle-Button oben rechts im Scanner. Standard: Aus.

### F032: Dark Mode Design ✅
Adaptives Farbschema. GlassBox dunkleres Glass. BackgroundView mit Mint-Glow.

### F033: Push-Benachrichtigungen ✅
Lokale Notifications am fälligen Tag. Name + Raum. Uhrzeit einstellbar. Pro Pflanze aktivierbar.

### F034: Apple Kalender Integration ✅
Eigener Kalender "Pflanzbar 🌱". Wiederkehrende Events. Auto-Update nach Gießen. Event-Löschung bei Pflanzen-Löschung.

### Fix: Pflanzenkarte in der Sammlung ✅
Reiter entfernt, Pfeile entfernt, "Heute" → "Aufgaben", Düngen-Button eingefügt.

### Nice to have: Scanner mit Action Button ✅
App Shortcut registriert. iPhone Action Button → Scanner öffnet sich direkt.

---

## Design ✅
Design mit User Stories abgeglichen. Designrichtlinien berücksichtigt. Wiederholende Elemente ermittelt. Dynamic Island berücksichtigt.

---

## Zusätzliche Features (nicht im Miro-Board)

### F035: Entdecken-Tab (Empfehlungen & Kategorien) ✅
30 kuratierte Pflanzen-Empfehlungen mit Bildern. Kategorien: Hängepflanzen, Sukkulenten, Pflegeleicht. Horizontal scrollbare Karten. Detail-Navigation.

### F036: Pflanzen-Quiz ✅
3 thematische Quizze ("Pflege-Basics", "Häufige Fehler", "Nachhaltig pflegen") mit je 3 Fragen, Erklärungen, Scoring und Replay.

### F037: Tipps & Tricks Artikel ✅
25 Artikel in 4 Kategorien (Pflanzen Basics, Häufige Fehler, Good to know, Nachhaltig). Pro-Tipps, Bilder, Lesezeit, "Hilfreich?"-Feedback.

### F038: Mythos oder Wahrheit ✅
8 Pflanzen-Mythen mit Auflösung ("Mythos"/"Teilweise wahr"/"Wahr"). Interaktive Karten zum Aufklappen.

### F039: Wikipedia-Übersetzung (Translation Framework) ✅
On-Device EN→DE Übersetzung der Pflanzenbeschreibung und Pflege-Tipps. Toggle-Button "Auf Deutsch übersetzen" / "Original anzeigen". Wissenschaftliche Namen werden nicht mitübersetzt.

### F040: Control Center Widget ✅
"Pflanze scannen" Button im iOS 18+ Kontrollzentrum. Öffnet die App direkt im Scanner-Tab.

### F041: Live Activity ✅
Live Activity Widget für Gieß-Erinnerungen (in Widget-Extension Bundle registriert).

### F042: Entdecken Pflanzen-Detailseite ✅
Eigene Detailseite für empfohlene Pflanzen mit Pflegeübersicht, Wachstumstipps, häufige Probleme und Wunschliste-Button.

### F043: Plantbook-Suche im Entdecken-Tab ✅
Separate Suchfunktion im Entdecken-Tab mit Live-Ergebnissen aus Open Plantbook API. Wunschliste-Toggle pro Suchergebnis.

### F044: Tip-Kategorie-Filter ✅
Filtern der Tipps & Tricks nach Kategorien: "Pflanzen Basics", "Häufige Fehler", "Good to know", "Nachhaltig". Eigene Filteransicht mit Topic-Auswahl.
