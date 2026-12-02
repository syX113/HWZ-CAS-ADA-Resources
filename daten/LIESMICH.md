# Datenbestand CAS Applied Data Analytics

Kursstand 2025, Geschäftsjahr 1. Januar bis 31. Dezember 2025, für alle Kurstage.

Alle Übungen der Tage 3 bis 8 arbeiten mit diesem Bestand. Er liegt hier in
der Form, in der die Quellsysteme ihn anliefern: Tagesdateien, Monatsdateien,
Vollabzüge, Micro-Batches. Für die Tage 7 und 8 lädt
[`Snowflake Setup/setup.sql`](../Snowflake%20Setup/setup.sql) genau diese
Dateien in Snowflake.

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
| Ladeschnitt | 1. Januar 2026, 00.00 Uhr |
| Stammdaten und Referenzdaten | vollständig |

## Aufbau

```text
daten/
  shop/bestellung/          365 Tagesdateien bestellung_2025-MM-TT.csv, eine davon 0 Byte
  shop/bestellposition/     365 Tagesdateien bestellposition_2025-MM-TT.csv
  crm/                      3 Vollabzüge (15. März, 15. Juli, 15. November), gepackt
  pim/                      artikel.csv, preishistorie.csv
  lager/                    12 Monatsdateien bestand_2025-MM.csv.gz, Tagesbestand
  retoure/                  retoure.csv
  altsystem/                rechnungszeile.csv.gz (UK, GBP, englische Spalten), artikelcode.csv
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

Die Keys verbinden die Quellen so. Die Beziehungen sind fachlich gemeint:
Im Bestand gibt es Verweise ohne Gegenstück, siehe unten. Das Altsystem hat
keine Verbindung zu den übrigen Quellen.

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
| Encoding | UTF-8, **ausser** `referenz/retourengrund.csv` und `altsystem/artikelcode.csv`: **Latin-1** |
| Dezimalzeichen | Punkt, **ausser** in zwölf absichtlich fehlerhaften Positionszeilen |
| Timestamps der Bewegungsdaten | lokale Zeit, `YYYY-MM-DD hh:mm:ss` |
| Timestamps im Event Stream | **UTC**, ISO 8601 mit `Z` |
| Keys | mit Präfix: `B0012345`, `K000457`, `A13842`, `L07`, `R000123` |
| Fehlender Wert | leeres Feld, nicht `NULL`, `NA` oder `-1` |

> [!IMPORTANT]
> Die Unterscheidung zwischen lokaler Zeit und UTC ist keine Formalie. Ein
> Event um 23.40 Uhr UTC gehört zum Folgetag, wenn man es mit dem
> Bestelldatum in Schweizer Zeit verbindet.

## Erste Schritte

Mit den Lesefunktionen des Repositorys:

```python
from tools.data import read_orders, read_order_lines

orders = read_orders()            # alle Tagesdateien, die leere wird übersprungen
lines = read_order_lines()
print(len(orders), len(lines))    # 58110 84310
```

Von Hand, wenn das Einlesen selbst Thema ist:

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

## Was in diesem Bestand nicht glatt ist

Die Abweichungen sind Lehrstoff. Sie werden nicht bereinigt.

| Beobachtung | Umfang |
|---|---:|
| Tagesdatei mit 0 Byte, nicht einmal eine Kopfzeile | `bestellung_2025-02-12.csv` |
| Positionen mit Komma als Dezimalzeichen | 12 |
| Positionen mit Menge null | 6 |
| Positionen ohne gültige Bestellung | 141 |
| Bestellungen ohne Status | 25 |
| Bestellungen mit Kundennummer ohne Stammsatz | 1'495 |
| Dubletten innerhalb eines CRM-Vollabzugs, Name in Grossbuchstaben | 37, 38, 39 |
| Artikel ohne Kategorie | 60 |
| Preishistorie ohne Gültigkeitsende | alle Sätze |
| Lagertage ohne Daten | 8 von 365 |
| Retouren ohne gültigen Bestellbezug | 53 |
| Event-Dubletten über die Lieferungen | 1'500 |
| Events nach dem Ladeschnitt | 250 |
| Events zu Artikeln ohne Stammsatz | 640 |
| Rechnungszeilen des Altsystems ohne Kundennummer | 127'216 |

Ein Vollabzug enthält alle bis dahin angelegten Kunden. Dieselbe Kundennummer
in zwei Vollabzügen ist deshalb keine Dublette, sondern der Normalfall.

## Herkunft

| Bestandteil | Quelle | Lizenz |
|---|---|---|
| Shop, CRM, PIM, Lager, Retouren, Web-Tracking | theLook eCommerce, Google | öffentlich zugänglich, synthetisch erzeugt |
| Altsystem UK | Online Retail II, UCI Machine Learning Repository, Chen, D. (2012), [doi:10.24432/C5CG6D](https://doi.org/10.24432/C5CG6D) | CC BY 4.0 |
| Feiertage | Nager.Date | MIT |
| Wechselkurse | Frankfurter, Kurse der Europäischen Zentralbank | quelloffen |

Der Bestand enthält keine echten Personendaten.
