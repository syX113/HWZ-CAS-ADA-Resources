# Daten für Übung 1 und Übung 2

## Kleiner Auszug für Übung 1

Alle Bestellungen von zwölf Kunden aus dem Datenbestand 2025 und deren Positionen. Übung 1 arbeitet damit ohne pandas, und jede Zahl lässt sich von Hand nachrechnen. Spalten, Schreibweise und Reihenfolge der Zeilen entsprechen den Tagesdateien unter `daten/shop/`.

| Datei | Zeilen | Inhalt |
|---|---:|---|
| `bestellung_klein.csv` | 33 | Bestellungen von 12 Kunden, Spalten wie in `daten/shop/bestellung/` |
| `bestellposition_klein.csv` | 61 | Positionen dieser Bestellungen, Spalten wie in `daten/shop/bestellposition/` |

### Ableitung

`make_extract.py` liest alle Tagesdateien unter `daten/shop/bestellung/` und `daten/shop/bestellposition/`, behält die Bestellungen der zwölf Kunden und deren Positionen und übernimmt die Zeilen unverändert. Die leere Tagesdatei vom 12.2.2025 wird übersprungen. Aufruf aus dem Hauptordner des Repositorys:

```bash
uv run python tag05_python/daten/make_extract.py
```

### Auswahl der Kunden

| Kunde | Bestellungen | Grund der Auswahl |
|---|---:|---|
| K017600 | 4 | vier verschiedene Status: abgeschlossen, storniert, retourniert, versandt |
| K054190 | 2 | eine Position mit Dezimalkomma (Bestellung B0067834) |
| K016757 | 4 | Bestellung B0021033 ohne Status in der Bestelldatei |
| K041959 | 4 | darunter eine stornierte und eine retournierte |
| K014068 | 4 | darunter eine stornierte und eine retournierte |
| K000952 | 3 | gemischte Status |
| K001916 | 3 | eine davon storniert |
| K001967 | 3 | keine storniert |
| K000613 | 2 | eine retourniert |
| K000244 | 2 | beide storniert |
| K013705 | 1 | storniert |
| K005537 | 1 | versandt |

### Eigenschaften des Auszugs

- 7 stornierte Bestellungen und 1 Bestellung ohne Status, insgesamt 26 nicht stornierte Bestellungen von 10 Kunden.
- Die Menge ist in allen Positionen 1, wie in 84'304 der 84'310 Positionen des Datenbestands.
- Artikel A21434 kommt zweimal vor, einmal in einer stornierten und einmal in einer retournierten Bestellung.
- Umsatz ohne stornierte Bestellungen, Dezimalkomma korrigiert: 3'501.28.

## Gesicherte Feiertage für Übung 2

`feiertage_ch_2025_v4.json` ist die Response der API Nager.Date auf `https://nagerholidays.com/api/v4/Holidays/CH/2025`, abgerufen am 22. Dezember 2026. Übung 2 («Bestellungen je Tag und Feiertage») und das Begleitnotebook lesen die Datei, wenn die API nicht erreichbar ist.

Sie enthält 33 Einträge an 23 Tagen. Vier davon gelten landesweit (`nationalHoliday`), `subdivisionCodes` ist dort `null`. Bei den anderen steht in diesem Feld die Liste der Kantone.

Dieselben 33 Einträge liegen in `daten/referenz/feiertage_ch_2025.json`, abgerufen mit der früheren Version v3. Dort heissen die Felder `global` und `counties`, und `localName` führt den deutschen Namen, den es in v4 nicht mehr gibt. Tag 7 und Tag 8 arbeiten mit dieser Datei.
