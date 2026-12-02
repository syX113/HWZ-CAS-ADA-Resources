# Leseweg vorhersagen

| Format | Richtzeit | Sozialform |
|---|---|---|
| Vorhersage | 15 Minuten (10 einzeln, 5 zu zweit) | einzeln, dann zu zweit |

## Ausgangslage

Das Datenteam hat den Lagerbestand 2025 aus den zwölf Monatsdateien in eine
Parquet-Datei umgeschrieben: eine Row Group je Monat, nach Datum und Artikel
sortiert, komprimiert mit Snappy. Bevor die Logistik darauf zugreift, will das
Team vorhersagen, wie viele Daten zwei typische Queries lesen.

## Material

### Footer der Datei `bestand_2025.parquet`

Datei 5'280 KB, 1'782'501 Zeilen, Spalten `datum`, `artikel_id`, `lager_id`,
`bestand`. Footer 5.5 KB. 1 KB = 1'000 Byte. RG steht für Row Group.

#### Statistiken: kleinster und grösster Wert je Row Group

| RG | Zeilen | `datum` | `artikel_id` | `lager_id` |
|---:|---:|---|---|---|
| 1 | 154'783 | 1.1. bis 31.1. | A00005 bis A29120 | L01 bis L10 |
| 2 | 129'818 | 1.2. bis 28.2. | A00005 bis A29120 | L01 bis L10 |
| 3 | 149'790 | 1.3. bis 31.3. | A00005 bis A29120 | L01 bis L10 |
| 4 | 144'797 | 1.4. bis 30.4. | A00005 bis A29120 | L01 bis L10 |
| 5 | 154'783 | 1.5. bis 31.5. | A00005 bis A29120 | L01 bis L10 |
| 6 | 149'790 | 1.6. bis 30.6. | A00005 bis A29120 | L01 bis L10 |
| 7 | 149'790 | 1.7. bis 31.7. | A00005 bis A29120 | L01 bis L10 |
| 8 | 154'783 | 1.8. bis 31.8. | A00005 bis A29120 | L01 bis L10 |
| 9 | 144'797 | 1.9. bis 30.9. | A00005 bis A29120 | L01 bis L10 |
| 10 | 154'783 | 1.10. bis 31.10. | A00005 bis A29120 | L01 bis L10 |
| 11 | 144'797 | 1.11. bis 30.11. | A00005 bis A29120 | L01 bis L10 |
| 12 | 149'790 | 1.12. bis 31.12. | A00005 bis A29120 | L01 bis L10 |

#### Grösse der Column Chunks in KB

| RG | `datum` | `artikel_id` | `lager_id` | `bestand` |
|---:|---:|---:|---:|---:|
| 1 | 0.7 | 274.6 | 78.2 | 97.7 |
| 2 | 0.6 | 233.9 | 65.6 | 82.0 |
| 3 | 0.7 | 266.4 | 75.7 | 94.6 |
| 4 | 0.7 | 258.3 | 73.2 | 91.5 |
| 5 | 0.7 | 274.6 | 78.2 | 97.7 |
| 6 | 0.7 | 266.4 | 75.7 | 94.6 |
| 7 | 0.7 | 266.4 | 75.7 | 94.6 |
| 8 | 0.7 | 274.6 | 78.2 | 97.7 |
| 9 | 0.7 | 258.3 | 73.2 | 109.6 |
| 10 | 0.7 | 274.6 | 78.2 | 112.1 |
| 11 | 0.7 | 258.3 | 73.2 | 107.1 |
| 12 | 0.7 | 266.4 | 75.7 | 113.3 |
| Total | 8.6 | 3'172.8 | 900.5 | 1'192.5 |

### Bisherige Ablage zum Vergleich

Zwölf CSV-Dateien mit gzip. Dezember 652 KB gepackt, 3'735 KB entpackt; alle
zwölf zusammen 7'691 KB gepackt, 44'299 KB entpackt.

### Zwei Queries

- **Q1 Stichtag:** Bestand je Lager am 31.12.2025.
- **Q2 Verlauf:** Tagesbestand des Artikels A00005 über das ganze Jahr.

## Aufgabe

1. Sagen Sie für Q1 und Q2 voraus: Welche Row Groups und welche Column Chunks
   muss das Werkzeug lesen? Wie viele KB sind das, welcher Anteil der Datei? Wie
   viel wäre es bei der bisherigen CSV-Ablage?
2. Wie viele Leseaufträge können je Query höchstens parallel arbeiten?
3. Warum ist der Column Chunk `datum` je Row Group unter 1 KB gross,
   `artikel_id` aber über 230 KB?
4. Die Logistik stellt Q2 täglich für viele Artikel. Schlagen Sie eine Abhilfe
   vor und nennen Sie ihren Preis.

## Ergebnis

Je Query: gelesene Row Groups, Column Chunks, KB und Anteil. Eine Zahl zu 2, ein
Satz zu 3, eine Abhilfe mit Preis.

> [!TIP]
> Tipps und Lösung: [Lösungen/tag03_computing_cloud/uebung-3_leseweg-vorhersagen.md](../Lösungen/tag03_computing_cloud/uebung-3_leseweg-vorhersagen.md)
