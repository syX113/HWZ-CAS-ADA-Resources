# Datenbestand CAS Applied Data Analytics

Alle Übungen der Tage 3 bis 8 arbeiten mit diesem Bestand, dem Geschäftsjahr
2025 eines Onlinehändlers. Er liegt hier in der Form, in der die Quellsysteme
ihn anliefern: Tagesdateien, Monatsdateien, Vollabzüge und Micro-Batches. Für
die Tage 7 und 8 lädt
[`Snowflake Setup/setup.sql`](../Snowflake%20Setup/setup.sql) dieselben Dateien
in Snowflake.

## Der Fall

Ein international tätiger Onlinehändler für Bekleidung und Accessoires mit
Konzernsitz in Zürich beliefert Kundschaft in 14 Ländern aus zehn
Verteilzentren. Berichtswährung ist der Schweizer Franken. Anfang 2025 wurde
ein britischer Geschenkartikelhändler übernommen. Dessen Kassensystem läuft
unverändert weiter: eigene Artikelnummern, Beträge in Pfund, kein Kundenstamm,
eigene Stornologik.

## Zeitraum

| Bereich | Stand |
|---|---|
| Bewegungsdaten | 1. Januar bis 31. Dezember 2025, 365 Tage |
| Ladeschnitt | 1. Januar 2026, 00.00 Uhr; danach folgen noch 224 Retouren und 250 Events |
| Kundenstamm | drei Vollabzüge: 15. März, 15. Juli und 15. November 2025 |
| Artikel, Preise und Referenzdaten | ganzes Jahr 2025 |

## Aufbau

```text
daten/
  shop/bestellung/          365 Tagesdateien bestellung_2025-MM-TT.csv, eine davon 0 Byte
  shop/bestellposition/     365 Tagesdateien bestellposition_2025-MM-TT.csv
  crm/                      3 Vollabzüge kunde_2025-MM-TT.csv.gz
  pim/                      artikel.csv, preishistorie.csv
  lager/                    12 Monatsdateien bestand_2025-MM.csv.gz mit Tagesbeständen
  retoure/                  retoure.csv
  altsystem/                rechnungszeile.csv.gz (GBP, englische Spaltennamen), artikelcode.csv
  web/erstlieferung/        73 Micro-Batches events_NNNN.jsonl.gz
  web/nachlieferung_1..3    Nachlieferungen mit Dubletten und Late Events
  referenz/                 lager, kanal, retourengrund, Feiertage CH und GB, Wechselkurse GBP
```

Gepackte Dateien (`.gz`) liest pandas direkt: `pd.read_csv(pfad, sep=";")`
erkennt die Endung.

| Quelle | Zeilen |
|---|---:|
| Bestellungen | 58'110 |
| Bestellpositionen | 84'310 |
| Kundenzeilen aus drei Vollabzügen | 262'878 |
| Artikel | 29'120 |
| Preissätze | 49'429 |
| Bestandszeilen | 1'782'501 |
| Retouren | 8'581 |
| Rechnungszeilen Altsystem | 516'384 |
| Artikelcodes Altsystem | 3'955 |
| Web-Events roh | 830'157 |

## Zusammenhänge

Das Diagramm zeigt, über welche Keys die Quellen zusammenhängen. Einzelne
Verweise haben im Bestand kein Gegenstück, siehe
[Besonderheiten](#besonderheiten-im-datenbestand). Das Altsystem ist mit den
übrigen Quellen nicht verbunden.

```mermaid
erDiagram
    kunde ||--o{ bestellung : "kunde_id"
    kanal ||--o{ bestellung : "kanal"
    bestellung ||--|{ bestellposition : "bestell_id"
    artikel ||--o{ bestellposition : "artikel_id"
    artikel ||--o{ preishistorie : "artikel_id"
    artikel ||--o{ bestand : "artikel_id"
    lager ||--o{ bestand : "lager_id"
    lager ||--o{ artikel : "lager_id"
    bestellung ||--o{ retoure : "bestell_id"
    kunde ||--o{ retoure : "kunde_id"
    artikel ||--o{ retoure : "artikel_id"
    lager ||--o{ retoure : "lager_id"
    retourengrund ||--o{ retoure : "grund_id"
    kunde ||--o{ event : "kunde_id"
    artikel ||--o{ event : "artikel_id"
    kanal ||--o{ event : "kanal"
    artikelcode ||--o{ rechnungszeile : "StockCode"
```

## Vereinbarungen über alle Dateien

| Punkt | Festlegung |
|---|---|
| Trennzeichen CSV | Semikolon `;` |
| Encoding | UTF-8; `referenz/retourengrund.csv` und `altsystem/artikelcode.csv` sind in Latin-1 gespeichert |
| Dezimalzeichen | Punkt; zwölf Positionszeilen enthalten absichtlich ein Komma |
| Timestamps in Shop und Altsystem | `YYYY-MM-DD hh:mm:ss`, lokale Zeit ohne Angabe der Zeitzone; im Shop Schweizer Zeit |
| Timestamps im Event Stream | ISO 8601 mit `Z`, also UTC |
| Datum ohne Uhrzeit | `YYYY-MM-DD`, etwa in Retouren, Preisen und Beständen |
| Keys | mit Präfix: `B0012345`, `K000457`, `A13842`, `L07`, `R000123`; Altsystem mit eigenen Nummern |
| Fehlender Wert | leeres Feld; CRM (Ort) und PIM (Marke, Bezeichnung) liefern teilweise den Text `nan` |

> [!IMPORTANT]
> Nur der Event Stream führt UTC. Ein Event um 23.40 Uhr UTC gehört in Schweizer
> Zeit bereits zum nächsten Tag. Wer Events mit Bestellungen verbindet, rechnet
> die Zeit zuerst um.

## Erste Schritte

Mit den Lesefunktionen des Repositorys:

```python
from tools.data import read_orders, read_order_lines

orders = read_orders()            # alle Tagesdateien, die leere wird übersprungen
lines = read_order_lines()
print(len(orders), len(lines))    # 58110 84310
```

Ohne die Lesefunktionen, nur mit pandas:

```python
import glob
import os
import pandas as pd

def read_daily_files(pattern: str) -> pd.DataFrame:
    """Liest Tagesdateien und überspringt die leere Datei."""
    parts = []
    for path in sorted(glob.glob(pattern)):
        if os.path.getsize(path) == 0:      # bestellung_2025-02-12.csv hat 0 Byte
            continue                        # sonst: EmptyDataError
        parts.append(pd.read_csv(path, sep=";", dtype=str))
    return pd.concat(parts, ignore_index=True)

orders = read_daily_files("daten/shop/bestellung/*.csv")
```

## Besonderheiten im Datenbestand

Mit diesen Fehlern und Lücken arbeiten die Übungen, deshalb bleiben sie in den
Dateien stehen.

| Besonderheit | Umfang |
|---|---:|
| Tagesdatei mit 0 Byte, auch ohne Kopfzeile | `bestellung_2025-02-12.csv` |
| Positionen mit Komma als Dezimalzeichen | 12 |
| Positionen mit Menge null | 6 |
| Positionen ohne gültige Bestellung | 141 |
| Bestellungen ohne Status | 25 |
| Bestellungen mit Kundennummer ohne Stammsatz | 1'495 |
| Dubletten innerhalb eines CRM-Vollabzugs, Name in Grossbuchstaben | 37, 38, 39 |
| Kundenzeilen ohne Ort (leeres Feld oder Text `nan`) | 2'730 |
| Länder im CRM, zwei davon doppelt (`Spain` und `España`, `Germany` und `Deutschland`) | 16 Schreibweisen für 14 Länder |
| Artikel ohne Kategorie | 60 |
| Preishistorie ohne Gültigkeitsende | alle Sätze |
| Lagertage ohne Daten | 8 von 365 |
| Retouren ohne gültigen Bestellbezug | 53 |
| Event-Dubletten über die Lieferungen | 1'500 |
| Events nach dem Ladeschnitt, in UTC gerechnet | 250 |
| Events zu Artikeln ohne Stammsatz | 640 |
| Rechnungszeilen des Altsystems ohne Kundennummer | 127'216 |

Ein Vollabzug enthält alle bis dahin angelegten Kunden. Die meisten
Kundennummern kommen daher in mehreren Vollabzügen vor; als Dublette zählt eine
Kundennummer erst, wenn sie im selben Abzug zweimal steht.

## Herkunft

| Bestandteil | Quelle | Lizenz |
|---|---|---|
| Shop, CRM, PIM, Lager, Retouren, Web-Tracking | theLook eCommerce, Google | öffentlich zugänglich, synthetisch erzeugt |
| Altsystem UK | Online Retail II, UCI Machine Learning Repository, Chen, D. (2012), [doi:10.24432/C5CG6D](https://doi.org/10.24432/C5CG6D) | CC BY 4.0 |
| Feiertage | Nager.Date | MIT |
| Wechselkurse | Frankfurter, Kurse der Europäischen Zentralbank | quelloffen |

Der Bestand enthält keine echten Personendaten.
