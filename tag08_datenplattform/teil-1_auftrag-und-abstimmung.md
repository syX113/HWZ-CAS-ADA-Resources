# Teil 1: Auftrag und Abstimmung

## Auftrag

Die Leitung E-Commerce des Onlinehändlers will wissen, ob sich Produktansichten
im Webshop in Umsatz übersetzen:

> Wie viel Umsatz entsteht je Produktansicht, je Monat und Kategorie des
> Geschäftsjahres 2025?

Die Antwort braucht zwei Geschäftsprozesse aus zwei Systemen: Bestellungen aus
dem Shop-Backend (Tagesdateien, Lokalzeit) und Ansichten aus dem Web-Tracking
(laufender Event Stream, UTC). Vier Teams bauen dafür in der Datenbank
`CAS_ADA` eine gemeinsame Plattform. Zwei weitere Prozesse, Lagerbestand und
Retoure, kommen dazu, weil die Plattform mehr als eine Frage beantworten soll.

Geschäftsjahr 1.1. bis 31.12.2025. Ladeschnitt **1.1.2026, 00.00 Uhr
Europe/Zurich**: Alle Kennzahlen gelten bis zu diesem Zeitpunkt.

## Teams

| Team | Prozess | Fact Table | Grain | Kennzahl | Quellen | eigene Dimension |
|---|---|---|---|---|---|---|
| A | Bestellung | `fakt_bestellung` | Bestellposition | `umsatz`, `menge`, additiv | Shop-Backend, CRM | `dim_kunde` |
| B | Produktansicht | `fakt_ansicht` | Tag, Besucher, Artikel, Kanal | `ansichten`, additiv | Web-Tracking (Event Stream), PIM | `dim_artikel` |
| C | Lagerbestand | `fakt_lagerbestand` | Tag, Artikel, Lager | `bestand`, semi-additiv | Lagerverwaltung | `dim_lager` |
| D | Retoure | `fakt_retoure` | Retoure | `retourwert`, `menge`, additiv | Retourenportal | `dim_grund` |

Das Plattform-Team (Kursleitung) stellt die Landing Zone, `dim_datum` und
`dim_kanal` bereit. Im Team wechseln je Sprint drei Rollen: Ingestion,
Modellierung, Qualität. Team B ist technisch am anspruchsvollsten (Event Stream,
JSON, Zeitzonen), Team C fachlich (Bestand ist nicht über die Zeit summierbar).

## Plattform

| Schema | Inhalt | Schreibrecht |
|---|---|---|
| `plattform` | Landing Zone `@plattform.landezone`, File Formats `ff_csv`, `ff_csv_latin1`, `ff_json`, `ff_json_array` | Plattform-Team |
| `raw_referenz` | Kanäle und Feiertage | Plattform-Team |
| `raw_shop`, `raw_crm` | Shop-Backend, CRM | Team A |
| `raw_pim`, `raw_web` | Produktstamm, Event Stream | Team B |
| `raw_lager` | Lagerverwaltung | Team C |
| `raw_retoure` | Retourenportal | Team D |
| `core`, `mart`, `qualitaet` | Core Layer, Dimensionen und Fact Tables, Prüfungen | alle Teams |

Die Landing Zone enthält die Dateien so, wie die Systeme sie liefern, je Quelle
ein Ordner: `shop/bestellung/` und `shop/bestellposition/` (je 365
Tagesdateien), `crm/` (drei Vollabzüge), `pim/`, `lager/` (zwölf
Monatsdateien), `retoure/`, `referenz/` und `web/erstlieferung/` (73
Micro-Batches). Nachlieferungen des Event Streams landen in `web/`.

## Vorgaben des Plattform-Teams

Verbindlich für alle Teams, damit vier Teilmodelle zusammenpassen:

| Gegenstand | Vorgabe |
|---|---|
| Namen | Tabellen und Spalten deutsch wie die Quellspalten und wie an Tag 7 (`dim_kunde`, `fakt_bestellung`, `kunde_sid`, `bestelltag`). Aliasse und CTEs in Queries englisch. |
| RAW | Fachspalten als Text, wie geliefert, ohne Bereinigung. Dazu je Zeile `quelldatei`, `zeilennummer`, `geladen_am`. |
| CORE | Typen explizit, Business Key eindeutig, nichts stillschweigend entfernen: Auffälliges wird gekennzeichnet. |
| Surrogate Key | `NUMBER` aus einer Sequenz je Dimension, stabil über alle Ladeläufe. |
| Platzhalter | Surrogate Key `-1`, Business Key und Texte `'UNBEKANNT'`, wie an Tag 7. |
| Gültigkeit | halboffen: `gueltig_ab <= Tag < gueltig_bis`, offenes Ende `9999-12-31`. |
| Zeit | Timestamps in UTC, der Tag wird in Europe/Zurich abgeleitet (Aufgabe 1.3). |
| Governance | Jede Tabelle in CORE und MART trägt fünf Angaben als Kommentar (siehe unten). |
| Wiederholbarkeit | Jede Datei lässt sich ein zweites Mal ausführen, ohne dass sich ein Ergebnis ändert. |
| Dateikopf | Objekte, Grain, Kontrollwert, Ladeschnitt, Kontext (Rolle, Warehouse). |

Die fünf Governance-Angaben stehen im Kommentar des Objekts, damit sie mit dem
Objekt wandern und sich abfragen lassen:

```sql
COMMENT ON TABLE core.bestellung IS $$
owner:            Team A
classification:   vertraulich
source_lineage:   raw_shop.bestellung
contract_version: 1.0
freshness_slo:    verfügbar bis 03.00 des Folgetags
$$;
```

`classification` kennt die vier Stufen aus Tag 4: öffentlich, intern,
vertraulich, streng vertraulich. Zwei Regeln der Plattform:

- Eine Tabelle mit einer Spalte, die auf eine Person verweist (`kunde_id`,
  `besucher_id`, `name`, `email`), ist mindestens vertraulich.
- Ein abgeleitetes Objekt erbt die strengste Stufe aller Objekte, aus denen es
  entsteht (Maximumprinzip). Tiefer eingestuft wird nur nach einer benannten
  Regel, etwa einer Mindestzahl von Personen je Zelle einer Auswertung.

## Aufgabe 1.1: Bus Matrix

| Format | Richtzeit | Sozialform |
|---|---|---|
| Skizze | 5 Minuten | Plenum, ein Team je Zeile |

### Ausgangslage

Tag 7 hat die Bus Matrix der vier Prozesse als Zielbild gezeigt. Bevor eine
Zeile Code entsteht, wird sie verbindlich: Jedes Team bestätigt seine Zeile
und begründet jedes Kreuz mit dem Grain. Eine Dimension, die zwei Teams
verwenden, muss bei beiden gleich aussehen; eine spätere Änderung am Key
trifft jede Fact Table, die sie verwendet.

### Material

[Bus Matrix](vorlagen/bus-matrix_vorlage.md) mit den sechs Dimensionen
`dim_datum`, `dim_artikel`, `dim_kunde`, `dim_kanal`, `dim_lager` und
`dim_grund`.

### Aufgabe

1. Welche der sechs Dimensionen braucht jede der vier Fact Tables? Jedes Team
   bestätigt seine Zeile und begründet jedes Kreuz mit dem Grain.
2. Welche Dimension verlangt die meiste Abstimmung, und welches Team hängt am
   stärksten von der Arbeit der anderen ab?
3. In welcher Reihenfolge stimmen die Teams die Dimensionen ab?

### Ergebnis

Bestätigte Bus Matrix mit Spalten- und Zeilensummen, zwei Sätze zur
Auswertung und die Reihenfolge der Abstimmung.

## Aufgabe 1.2: Beschlüsse zur eigenen Dimension

| Format | Richtzeit | Sozialform |
|---|---|---|
| Entscheidung | 10 Minuten | im Team, für die eigene Dimension |

### Ausgangslage

Key-Format und Platzhalter sind vorgegeben. Offen ist der fachliche Teil:
welche Attribute die Dimension führt und was bei einer Änderung geschieht.

### Material

| Team | Dimension | Quelle | Spalten |
|---|---|---|---|
| A | `dim_kunde` | CRM, drei Vollabzüge (15.3., 15.7., 15.11.2025) | `kunde_id`, `name`, `email`, `alter`, `geschlecht`, `ort`, `plz`, `region`, `land`, `akquisitionskanal`, `segment`, `erfasst_am` |
| B | `dim_artikel` | PIM: Artikelstamm und Preishistorie | `artikel_id`, `bezeichnung`, `marke`, `kategorie`, `abteilung`, `listenpreis`, `einstandspreis`, `sku`, `lager_id`; Preishistorie mit `gueltig_ab`, `listenpreis` |
| C | `dim_lager` | `referenz/lager.csv` | `lager_id`, `bezeichnung`, `breitengrad`, `laengengrad` |
| D | `dim_grund` | `referenz/retourengrund.csv` | `grund_id`, `bezeichnung`, `obergruppe` |

Zwei Beobachtungen aus den Quellen: Zwischen zwei CRM-Abzügen wechselt bei
vielen Kunden das `segment`. Der `ort` fehlt in einzelnen Abzügen und ist im
nächsten Abzug wieder derselbe.

### Aufgabe

1. Welche Attribute nimmt Ihre Dimension auf?
2. Welcher SCD-Typ gilt je Attribut (Type 1 überschreiben, Type 2 neue
   Version)?
3. Welche Spalten der Quelle bleiben bewusst draussen?

Team D legt zusätzlich fest, welches Datum den Tag einer Zeile von
`fakt_retoure` bestimmt. Die Kurzübung «Retourenquote je Monat» an Tag 7 hat
die Frage vorbereitet.

### Ergebnis

Eine Tabelle mit einer Zeile je Spalte der Quelle: aufnehmen ja oder nein,
Type, Begründung in einem Satz. Team D dazu das Datum von `fakt_retoure` mit
Begründung.

## Aufgabe 1.3: Ein Vorgang, zwei Kalendertage

| Format | Richtzeit | Sozialform |
|---|---|---|
| Vorhersage | 5 Minuten | im Team |

### Ausgangslage

Eine Kundin sieht am 1. März 2025 um 00.40 Uhr Schweizer Zeit eine Jacke an
und bestellt sie um 00.55 Uhr.

### Material

| System | gespeicherter Timestamp |
|---|---|
| Shop-Backend, `bestelldatum` | `2025-03-01 00:55:00` (Lokalzeit) |
| Web-Tracking, `zeitpunkt_utc` | `2025-02-28T23:40:00Z` (UTC) |

### Aufgabe

1. Auf welchen Tag fallen Ansicht und Bestellung, wenn jedes Team das Datum
   aus seinem eigenen Timestamp abschneidet?
2. Was zeigt dann eine Auswertung «Umsatz je Ansicht» für Februar und März?
3. Schätzen Sie: Wie viele der 58'110 Bestellungen fallen in UTC auf einen
   anderen Tag als in Lokalzeit, Dutzende, Hunderte oder Tausende?

### Ergebnis

Zwei Kalendertage, eine Schätzung und ein Satz, wie die Plattform den Tag
festlegt.

## Aufgabe 1.4: Gemeinsame Werte

| Format | Richtzeit | Sozialform |
|---|---|---|
| Entscheidung | 5 Minuten | im Team |

### Ausgangslage

Shop und Web-Tracking liefern beide einen Kanal, aber nicht mit denselben
Werten. Das Plattform-Team hat `referenz/kanal.csv` mit den Spalten
`kanal_id`, `gefuehrt_von` und `bezeichnung` vorbereitet. Ausserdem tragen
rund ein Viertel der Events keine `kunde_id`: Der Besucher war nicht
angemeldet.

### Material

| Quelle | Werte von `kanal` |
|---|---|
| Shop-Backend | Search, Organic, Facebook, Email, Display |
| Web-Tracking | Email, Adwords, YouTube, Facebook, Organic |

### Aufgabe

1. Search (Shop) und Adwords (Web) meinen beide bezahlte Suchanzeigen. Ein
   Satz in `dim_kanal` oder zwei?
2. Welchen Satz in `dim_kunde` erhält eine Ansicht ohne `kunde_id`? Denselben
   wie eine Bestellung, deren Kundennummer im CRM fehlt?

### Ergebnis

Zwei Entscheidungen mit je einem Satz Begründung.

## Aufgabe 1.5: Data Contract der eigenen Dimension

| Format | Richtzeit | Sozialform |
|---|---|---|
| Lücke in der Vorlage | 10 Minuten | im Team, für die eigene Dimension |

### Ausgangslage

Team A entwirft `fakt_bestellung` gegen `dim_artikel`, bevor Team B die
Dimension fertig hat. Grundlage ist der Data Contract: Er hält die Beschlüsse
aus 1.2 so fest, dass andere sich darauf verlassen können.

### Material

[Vorlage Data Contract](vorlagen/data-contract_vorlage.md) mit den
Versionsregeln.

### Aufgabe

1. Füllen Sie die Vorlage für Ihre Dimension aus, Version 1.0.
2. Nennen Sie je zwei Änderungen an Ihrer Dimension, die für die anderen
   Teams ein Breaking Change wären, und zwei Non-breaking Changes.

### Ergebnis

Data Contract als YAML, dazu vier Beispiele für Änderungen mit der neuen
Versionsnummer.

## Aufgabe 1.6: Reihenfolge beim Event Stream

| Format | Richtzeit | Sozialform |
|---|---|---|
| Reihenfolge | 5 Minuten | Zweiergruppen, Team B erklärt im Plenum |

### Ausgangslage

Team B lädt den Event Stream. Die Erstlieferung liegt schon in der Landing
Zone, drei Nachlieferungen folgen im Lauf des Tages. Ein Task führt eine
Anweisung nach Zeitplan aus; ein Stream merkt sich, welche Zeilen einer
Tabelle seit dem letzten Lesen neu sind. Fünf Anweisungen stehen bereit,
hier ungeordnet.

### Material

```sql
-- A
ALTER TASK raw_web.t_laden RESUME;
-- B
CREATE STREAM raw_web.event_neu ON TABLE raw_web.event APPEND_ONLY = TRUE;
-- C
CREATE TABLE raw_web.event (satz VARIANT, quelldatei VARCHAR,
                            zeilennummer NUMBER, geladen_am TIMESTAMP_LTZ);
-- D
COPY INTO raw_web.event FROM (SELECT $1, METADATA$FILENAME, ...
                              FROM @plattform.landezone/web/) ...;
-- E
CREATE TASK raw_web.t_laden WAREHOUSE = wh_team_b SCHEDULE = '5 MINUTES'
AS COPY INTO raw_web.event ...;
```

### Aufgabe

1. In welcher Reihenfolge laufen die Anweisungen?
2. Was fehlt im Core Layer, wenn B erst nach D ausgeführt wird?
3. Was zeigt Review 1, wenn A vergessen geht?

### Ergebnis

Eine Reihenfolge und zwei Sätze zu den Folgen.

> [!TIP]
> Tipps und Lösung: [Lösungen/tag08_datenplattform/teil-1_auftrag-und-abstimmung.md](../Lösungen/tag08_datenplattform/teil-1_auftrag-und-abstimmung.md)
