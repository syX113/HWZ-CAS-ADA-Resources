# Teil 1: Auftrag und Abstimmung

## Auftrag

Die Leitung E-Commerce des Onlinehändlers will wissen, ob sich Produktansichten
im Webshop in Umsatz übersetzen. Sie plant damit das Werbebudget 2026 und
erwartet die Zahlen am Ende des Projekttags:

> Wie viel Umsatz entsteht je Produktansicht, je Monat und Kategorie des
> Geschäftsjahres 2025?

Die Antwort braucht zwei Geschäftsprozesse aus zwei Systemen: Bestellungen aus
dem Shop-Backend (Tagesdateien, Lokalzeit) und Ansichten aus dem Web-Tracking
(laufender Event Stream, UTC). Vier Teams bauen dafür in der Datenbank
`CAS_ADA` eine gemeinsame Plattform. Zwei weitere Prozesse, Lagerbestand und
Retoure, kommen dazu, weil die Plattform mehr als eine Frage beantworten soll.

Das Geschäftsjahr dauert vom 1.1. bis 31.12.2025. Ladeschnitt ist der
**1.1.2026, 00.00 Uhr Europe/Zurich**; alle Kennzahlen gelten bis zu diesem
Zeitpunkt.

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

Im Plenum, 5 Minuten. Jedes Team spricht für seine Zeile.

### Ausgangslage

Tag 7 hat die Bus Matrix der vier Prozesse als Zielbild gezeigt. Bevor eine
Zeile Code entsteht, wird sie verbindlich. Eine Dimension, die zwei Teams
verwenden, muss bei beiden gleich aussehen, denn eine spätere Änderung am Key
trifft jede Fact Table, die sie verwendet.

### Unterlagen

[Bus Matrix](vorlagen/bus-matrix_vorlage.md) mit den sechs Dimensionen
`dim_datum`, `dim_artikel`, `dim_kunde`, `dim_kanal`, `dim_lager` und
`dim_grund`.

### Aufgabe

1. Welche der sechs Dimensionen braucht jede der vier Fact Tables? Jedes Team
   bestätigt seine Zeile und begründet jedes Kreuz mit dem Grain.
2. Welche Dimension verlangt die meiste Abstimmung?
3. Welches Team hängt am stärksten von der Arbeit der anderen ab?
4. In welcher Reihenfolge stimmen die Teams die Dimensionen ab?

Am Ende steht die bestätigte Bus Matrix mit Spalten- und Zeilensummen in der
Vorlage.

## Aufgabe 1.2: Beschlüsse zur eigenen Dimension

Im Team, 10 Minuten, für die eigene Dimension.

### Ausgangslage

Key-Format und Platzhalter sind vorgegeben. Offen ist der fachliche Teil, also
welche Attribute die Dimension führt und was bei einer Änderung geschieht. Das
CRM-Team will zum Beispiel Umsätze nach dem Kundensegment auswerten, das am
Tag der Bestellung galt.

### Unterlagen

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
3. Welche Spalten der Quelle lassen Sie draussen, und warum?

Team D legt zusätzlich fest, welches Datum den Tag einer Zeile von
`fakt_retoure` bestimmt. Die Kurzübung «Retourenquote je Monat» an Tag 7 hat
die Frage vorbereitet.

Halten Sie Ihre Beschlüsse in einer Tabelle fest, mit einer Zeile je Spalte
der Quelle: aufnehmen oder nicht, Type und eine kurze Begründung.

## Aufgabe 1.3: Ein Vorgang, zwei Kalendertage

Im Team, 5 Minuten.

### Ausgangslage

Eine Kundin sieht am 1. März 2025 um 00.40 Uhr Schweizer Zeit eine Jacke an
und bestellt sie um 00.55 Uhr. Die Leitung E-Commerce wird den Umsatz je
Ansicht Monat für Monat vergleichen.

### Unterlagen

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
4. Wie sollte die Plattform den Tag festlegen?

## Aufgabe 1.4: Gemeinsame Werte

Im Team, 5 Minuten.

### Ausgangslage

Das Marketing will Bestellungen und Ansichten je Kanal nebeneinanderlegen,
etwa für die bezahlte Suche. Shop und Web-Tracking liefern beide einen Kanal,
aber nicht mit denselben Werten. Das Plattform-Team hat `referenz/kanal.csv`
mit den Spalten `kanal_id`, `gefuehrt_von` und `bezeichnung` vorbereitet.
Ausserdem trägt rund ein Viertel der Events keine `kunde_id`, weil der
Besucher nicht angemeldet war.

### Unterlagen

| Quelle | Werte von `kanal` |
|---|---|
| Shop-Backend | Search, Organic, Facebook, Email, Display |
| Web-Tracking | Email, Adwords, YouTube, Facebook, Organic |

### Aufgabe

1. Search (Shop) und Adwords (Web) meinen beide bezahlte Suchanzeigen.
   Braucht `dim_kanal` dafür einen Satz oder zwei?
2. Welchen Satz in `dim_kunde` erhält eine Ansicht ohne `kunde_id`? Denselben
   wie eine Bestellung, deren Kundennummer im CRM fehlt?

Begründen Sie beide Entscheidungen kurz.

## Aufgabe 1.5: Data Contract der eigenen Dimension

Im Team, 10 Minuten, für die eigene Dimension.

### Ausgangslage

Team A entwirft `fakt_bestellung` gegen `dim_artikel`, bevor Team B die
Dimension fertig hat. Grundlage dafür ist der Data Contract. Er hält die
Beschlüsse aus 1.2 so fest, dass andere sich darauf verlassen können.

### Unterlagen

[Vorlage Data Contract](vorlagen/data-contract_vorlage.md) mit den
Versionsregeln.

### Aufgabe

1. Füllen Sie die Vorlage für Ihre Dimension aus, Version 1.0.
2. Nennen Sie zwei Änderungen an Ihrer Dimension, die für die anderen Teams
   ein Breaking Change wären, und zwei Non-breaking Changes. Welche
   Versionsnummer hätte der Data Contract jeweils danach?

Am Ende liegt der Data Contract als YAML-Datei vor.

## Aufgabe 1.6: Reihenfolge beim Event Stream

Zu zweit, 5 Minuten, danach erklärt Team B die Lösung im Plenum.

### Ausgangslage

Team B lädt den Event Stream. Die Erstlieferung liegt schon in der Landing
Zone, drei Nachlieferungen folgen im Lauf des Tages, und keine Ansicht darf
verloren gehen. Ein Task führt eine Anweisung nach Zeitplan aus; ein Stream
merkt sich, welche Zeilen einer Tabelle seit dem letzten Lesen neu sind. Fünf
Anweisungen stehen bereit, hier ungeordnet.

### Unterlagen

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

Beantworten Sie Frage 2 und 3 mit je einem Satz.

> [!TIP]
> Tipps und Lösung: [Lösungen/tag08_datenplattform/teil-1_auftrag-und-abstimmung.md](../Lösungen/tag08_datenplattform/teil-1_auftrag-und-abstimmung.md)
