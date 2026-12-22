# Zielarchitektur skizzieren

Zu dritt, 30 Minuten, danach 10 Minuten im Plenum.

## Ausgangslage

Die Geschäftsleitung des Onlinehändlers will vier neue Fähigkeiten. Das
Datenteam soll dafür eine analytische Zielarchitektur vorschlagen. Ihre Gruppe
skizziert den Entwurf auf einem A3-Blatt und vergleicht ihn danach im Plenum mit
den Entwürfen der anderen Gruppen.

## Unterlagen

### Anforderungen

1. Umsatz je Kategorie und Monat in CHF, für die Geschäftsleitung, monatlich
2. Kunden ohne Bestellung seit 90 Tagen, für das Marketing, wöchentlich
3. Verfügbarer Lagerbestand im Webshop, unmittelbar
4. Assistent für den Kundendienst, der Fragen zu Produkten und
   Garantiebedingungen beantwortet

### Randbedingungen

- Kundendaten unterliegen dem DSG.
- Das Datenteam besteht aus zwei Personen.
- Das Altsystem des übernommenen britischen Händlers wird in zwei Jahren
  abgelöst.

### Quellen im Datenbestand 2025

| Quelle | Lieferung heute | Menge 2025 |
|---|---|---|
| Shop: Bestellungen und Positionen | CSV, eine Datei je Tag | 58'110 Bestellungen, 84'310 Positionen |
| CRM: Kunden | Vollabzug dreimal im Jahr | 81'232 bis 94'082 Zeilen je Abzug |
| PIM: Artikel und Preise | CSV, Vollstand | 29'120 Artikel, 49'429 Preiseinträge |
| Lager: Tagesbestand | CSV gzip, eine Datei je Monat | 1'782'501 Zeilen, 10 Lager |
| Retouren | CSV, Vollstand | 8'581 Retouren, davon 224 vom 1. bis 10.1.2026 |
| Web-Events | JSON Lines gzip, Micro-Batches | 818'607 Events |
| Altsystem UK | CSV gzip, Vollexport | 516'384 Rechnungszeilen in GBP |
| Kurs-API GBP/CHF | API-Abruf, JSON | 255 Kurse |
| Produkt- und Garantiedokumente | Dateien in der Ablage des Produktmanagements | nicht im Datenbestand |

- Shop: 83 bis 304 Bestellungen je Tag; nur die Datei vom 12.2. ist leer.
- CRM: Abzüge vom 15.3., 15.7. und 15.11.
- Web-Events: 73 Micro-Batches zu je 5 Tagen, dazu 3 Nachlieferungen mit 11'550
  Events.
- Alle Lieferungen 2025 zusammen: 69.5 MB gespeichert, 358.9 MB entpackt.

### Vorlage für das A3-Blatt

```text
QUELLEN           PLATTFORM                                              NUTZUNG

+-----------+     +--------------+     +--------------+     +--------------+     +-----------------------+
| Shop      |     | Zone:        |     | Zone:        |     | Zone:        |     | 1 Umsatz je Kategorie |
| CRM       |     | Regel:       |     | Regel:       |     | Regel:       |     | 2 Kunden ohne         |
| PIM       | --> | Storage und  | --> | Storage und  | --> | Storage und  | --> |   Bestellung          |
| Lager     |     | Format:      |     | Format:      |     | Format:      |     | 3 Lagerbestand im     |
| Retouren  |     | Owner:       |     | Owner:       |     | Owner:       |     |   Webshop             |
| Web       |     +--------------+     +--------------+     +--------------+     | 4 Assistent           |
| Altsystem |                                                                    +-----------------------+
| Kurse     |     +---------------------------------+
| Dokumente |     | Zusatzbaustein für 4:           |
+-----------+     | Aktualisierung:                 |
                  | Zugriffsrechte:                 |
                  +---------------------------------+
```

### Pfeiltabelle

Nummerieren Sie die Pfeile in der Skizze und beschriften Sie jeden Pfeil in
einer Zeile der Tabelle. Als Weg kommen Batch, Micro-Batch, CDC oder Streaming
in Frage.

| Pfeil | von | nach | Weg | nötige Aktualität | Begründung |
|---:|---|---|---|---|---|
| 1 | | | | | |
| 2 | | | | | |
| 3 | | | | | |

## Aufgabe

1. Legen Sie die Zonen fest: Name, Regel, Storage und File Format, Owner.
2. Zeichnen Sie die Pfeile von den Quellen bis zu den Nutzungen und füllen Sie
   die Pfeiltabelle aus.
3. Eine Anforderung gehört nicht auf die analytische Plattform. Welche ist es,
   und warum?
4. Welcher Baustein kommt für den Assistenten dazu? Wie bleibt er aktuell, und
   wie bleiben die Zugriffsrechte gewahrt?
5. Prüfen Sie den Entwurf an den mentalen Modellen aus Teil 1: Reicht eine
   Maschine? Wo zählt Latenz, wo Throughput? Wonach partitionieren Sie die
   grösste Tabelle?

Am Ende liegen die beschriftete Skizze und die ausgefüllte Pfeiltabelle vor,
dazu zwei bis drei Sätze zu jeder der Fragen 3 bis 5. Bewahren Sie die Skizze
auf: An Tag 8 bauen Sie eine Datenplattform für denselben Händler und können sie
mit Ihrem Entwurf vergleichen.

> [!TIP]
> Tipps und Lösung: [Lösungen/tag03_computing_cloud/uebung-4_zielarchitektur-skizzieren.md](../Lösungen/tag03_computing_cloud/uebung-4_zielarchitektur-skizzieren.md)
