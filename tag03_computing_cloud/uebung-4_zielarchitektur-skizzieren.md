# Zielarchitektur skizzieren

Skizze mit Begründung · 30 Minuten in Gruppen zu drei, danach Vergleich im
Plenum

## Situation

Die Geschäftsleitung des Onlinehändlers will vier neue Fähigkeiten. Das
Datenteam soll dafür eine analytische Zielarchitektur vorschlagen, die an
Tag 8 gebaut wird. Ihre Gruppe skizziert den Entwurf auf einem A3-Blatt.

## Anforderungen

1. Umsatz je Kategorie und Monat in CHF, für die Geschäftsleitung, monatlich
2. Kunden ohne Bestellung seit 90 Tagen, für das Marketing, wöchentlich
3. Verfügbarer Lagerbestand im Webshop, unmittelbar
4. Assistent für den Kundendienst, der Fragen zu Produkten und
   Garantiebedingungen beantwortet

## Randbedingungen

- Kundendaten unterliegen dem DSG.
- Das Datenteam besteht aus zwei Personen.
- Das Altsystem des übernommenen britischen Händlers wird in zwei Jahren
  abgelöst.

## Quellen im Kursstand 2025

| Quelle | Lieferung heute | Menge 2025 |
|---|---|---|
| Shop: Bestellungen und Positionen | CSV, eine Datei je Tag | 58'110 Bestellungen, 84'310 Positionen; 83 bis 304 Bestellungen je Tag |
| CRM: Kunden | Vollabzug dreimal im Jahr (15.3., 15.7., 15.11.) | 81'232 bis 94'082 Zeilen je Abzug |
| PIM: Artikel und Preise | CSV, Vollstand | 29'120 Artikel, 49'429 Preiseinträge |
| Lager: Tagesbestand | CSV gzip, eine Datei je Monat | 1'782'501 Zeilen, 10 Lager |
| Retouren | CSV, Vollstand | 8'581 Retouren |
| Web-Ereignisse | JSON Lines gzip, 73 Mikro-Batches zu je 5 Tagen, dazu 3 Nachlieferungen | 818'607 Ereignisse, Nachlieferungen 11'550 |
| Altsystem UK | CSV gzip, Vollexport | 516'384 Rechnungszeilen in GBP |
| Kursdienst GBP/CHF | Webdienst | 255 Kurse für 2025 |
| Produkt- und Garantiedokumente | Dateien in der Ablage des Produktmanagements | nicht im Kursstand |

Alle Lieferungen 2025 zusammen: 69.5 MB gespeichert, 358.9 MB entpackt.

## Vorlage für das A3-Blatt

```
QUELLEN           PLATTFORM                                              NUTZUNG

+-----------+     +--------------+     +--------------+     +--------------+     +-----------------------+
| Shop      |     | Zone:        |     | Zone:        |     | Zone:        |     | 1 Umsatz je Kategorie |
| CRM       |     | Regel:       |     | Regel:       |     | Regel:       |     | 2 Kunden ohne         |
| PIM       | --> | Speicher und | --> | Speicher und | --> | Speicher und | --> |   Bestellung          |
| Lager     |     | Format:      |     | Format:      |     | Format:      |     | 3 Lagerbestand im     |
| Retouren  |     | Besitzer:    |     | Besitzer:    |     | Besitzer:    |     |   Webshop             |
| Web       |     +--------------+     +--------------+     +--------------+     | 4 Assistent           |
| Altsystem |                                                                    +-----------------------+
| Kurse     |     +---------------------------------+
| Dokumente |     | Zusatzbaustein für 4:           |
+-----------+     | Aktualisierung:                 |
                  | Zugriffsrechte:                 |
                  +---------------------------------+
```

Nummerieren Sie die Pfeile in der Skizze und beschriften Sie sie in einer
Tabelle, eine Zeile je Pfeil:

| Pfeil | von | nach | Verarbeitungsweg (Batch, Mikro-Batch, CDC, Streaming) | nötige Aktualität | Begründung |
|---|---|---|---|---|---|
| 1 | | | | | |
| 2 | | | | | |
| 3 | | | | | |

## Ihre Aufgabe

1. Legen Sie die Zonen fest: Name, Regel, Speicherform und File Format,
   Besitzer.
2. Zeichnen Sie die Pfeile von den Quellen bis zu den Nutzungen und füllen
   Sie die Pfeiltabelle aus.
3. Eine Anforderung gehört nicht auf die analytische Plattform. Welche, und
   warum?
4. Für den Assistenten: Welcher Baustein kommt dazu, wie bleibt er aktuell,
   und wie bleiben die Zugriffsrechte gewahrt?
5. Prüfen Sie den Entwurf an den mentalen Modellen aus Teil 1: Reicht eine
   Maschine? Wo zählt Latenz, wo Throughput? Wonach partitionieren Sie die
   grösste Tabelle?

## Ergebnis

Beschriftete Skizze auf A3, ausgefüllte Pfeiltabelle, je zwei bis drei
Sätze zu 3 bis 5. Die Skizze wird aufbewahrt und an Tag 8 mit der gebauten
Plattform verglichen.
