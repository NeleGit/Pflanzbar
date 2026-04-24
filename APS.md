# Getestete APIs

### 1. Perenual API
- **URL:** https://perenual.com/docs/api
- **API-Key:** Ja (kostenlos registrieren)
- **Getestete Endpunkte:**
  - `/api/species-list` – Pflanzenliste mit Suche (`?q=monstera`)
  - `/api/species/details/{id}` – Detailinfos zu einer Pflanze

**Ergebnis:**
- Liefert: `id`, `common_name`, `scientific_name`, `other_name`, `default_image`
- Free-Tier-Einschränkung: Pflanzen mit ID > ~3000 liefern bei `cycle`, `watering`, `sunlight` nur "Upgrade Plans To Premium..." statt echten Daten
- Bilder bei IDs > 3000 sind ein generisches Platzhalter-Bild (`upgrade_access.jpg`)
- `description` ist im Free-Tier `null`
- **Fazit: Nicht geeignet für Pflege-Texte im Free-Tier**

### 2. Trefle.io API
- **URL:** https://trefle.io
- **API-Key:** Ja (kostenlos registrieren)
- **Getestete Endpunkte:**
  - `/api/v1/plants/search?q=monstera` – Suche
  - `/api/v1/species/{slug}` – Detailinfos

**Ergebnis:**
- Liefert: `common_name`, `scientific_name`, `family`, `genus`, `common_names` (mehrsprachig), `distribution`, `images` (nach Kategorie: leaf, flower, habit, bark, fruit)
- Pflege-Felder (`growth.light`, `growth.atmospheric_humidity`, `specifications.toxicity` etc.) sind bei den meisten Pflanzen `null`
- Gute Bildqualität von PlantNet
- **Fazit: Gut für Taxonomie und Bilder, aber keine Pflege-Texte**

### 3. Wikipedia API (MediaWiki)
- **URL:** https://en.wikipedia.org/w/api.php
- **API-Key:** Nein (komplett kostenlos)
- **Wichtig:** `User-Agent` Header muss gesetzt werden, sonst 403-Fehler
- **Getestete Endpunkte:**
  - REST API: `/api/rest_v1/page/summary/{titel}` – nur erster Satz
  - MediaWiki API: `action=query&prop=extracts&explaintext=1` – vollständiger Artikeltext

**Ergebnis:**
- Liefert: Vollständiger Artikeltext als Plain Text, Thumbnail-Bild, Seitentitel
- Text ist nach Abschnitten (`== Überschrift ==`) strukturiert und parsbar
- **Englische Wikipedia hat bei 8/8 getesteten Pflanzen einen "Cultivation"-Abschnitt mit Pflege-Infos**
- Deutsche Wikipedia hat nur bei 2/8 Pflanzen Pflege-Infos
- **Fazit: Beste Quelle für Pflege-Texte – englische Wikipedia verwenden**

---

## Sprachvergleich: Deutsch vs. Englisch (Wikipedia)

| Pflanze | Deutsch Pflege | Englisch Pflege |
|---|---|---|
| Monstera deliciosa | ❌ | ✅ Cultivation + Indoor cultivation |
| Aloe vera | ❌ | ✅ Cultivation |
| Ficus elastica (Gummibaum) | ❌ | ✅ Cultivation and uses |
| Sansevieria trifasciata (Bogenhanf) | ❌ | ✅ Cultivation and uses |
| Epipremnum aureum (Efeutute) | ✅ Pflege als Zimmerpflanze | ✅ Cultivation and uses |
| Spathiphyllum (Einblatt) | ❌ | ✅ Cultivation and uses |
| Chlorophytum comosum (Grünlilie) | ❌ | ✅ Cultivation |
| Dracaena marginata (Drachenbaum) | ✅ Nutzung | ✅ Cultivation and uses |
| Zamioculcas zamiifolia | ❌ | ✅ Cultivation |

**Ergebnis: Englische Wikipedia = 8/8 ✅ | Deutsche Wikipedia = 2/8 ✅**

---

