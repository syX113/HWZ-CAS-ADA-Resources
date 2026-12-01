# Teil 1: Auftrag und Abstimmung

## Auftrag

Die Leitung E-Commerce des Onlinehändlers will wissen, ob sich Produktansichten
im Webshop in Umsatz übersetzen:

> Wie viel Umsatz entsteht je Produktansicht, je Monat und Kategorie des
> Geschäftsjahres 2025?

Die Antwort braucht zwei Geschäftsprozesse aus zwei Systemen: Bestellungen aus
dem Shop-Backend (Tagesdateien, Lokalzeit) und Ansichten aus dem Web-Tracking
(laufender Ereignisstrom, UTC). Vier Teams bauen dafür in der Datenbank
`CAS_ADA` eine gemeinsame Plattform. Zwei weitere Prozesse, Lagerbestand und
Retoure, kommen dazu, weil die Plattform mehr als eine Frage beantworten soll.

Geschäftsjahr 1.1. bis 31.12.2025. Ladeschnitt **1.1.2026, 00.00 Uhr
Europe/Zurich**: Alle Kennzahlen gelten bis zu diesem Zeitpunkt.

## Teams

| Team | Prozess | Fact Table | Grain | Kennzahl | Quellen | eigene Dimension |
|---|---|---|---|---|---|---|
| A | Bestellung | `fakt_bestellung` | Bestellposition | `umsatz`, `menge`, additiv | Shop-Backend, CRM | `dim_kunde` |
| B | Produktansicht | `fakt_ansicht` | Tag, Besucher, Artikel, Kanal | `ansichten`, additiv | Web-Tracking (Strom), PIM | `dim_artikel` |
| C | Lagerbestand | `fakt_lagerbestand` | Tag, Artikel, Lager | `bestand`, semi-additiv | Lagerverwaltung | `dim_lager` |
| D | Retoure | `fakt_retoure` | Retoure | `retourwert`, `menge`, additiv | Retourenportal | `dim_grund` |

Das Plattform-Team (Kursleitung) stellt die Landezone, `dim_datum` und
`dim_kanal` bereit. Im Team wechseln je Sprint drei Rollen: Ingestion,
Modellierung, Qualität. Team B ist technisch am anspruchsvollsten (Strom,
JSON, Zeitzonen), Team C fachlich (Bestand ist nicht über die Zeit summierbar).

## Plattform

| Schema | Inhalt | Schreibrecht |
|---|---|---|
| `plattform` | Landezone `@plattform.landezone`, Dateiformate `ff_csv`, `ff_csv_latin1`, `ff_json`, `ff_json_array` | Plattform-Team |
| `raw_referenz` | Kanäle und Feiertage | Plattform-Team |
| `raw_shop`, `raw_crm` | Shop-Backend, CRM | Team A |
| `raw_pim`, `raw_web` | Produktstamm, Ereignisstrom | Team B |
| `raw_lager` | Lagerverwaltung | Team C |
| `raw_retoure` | Retourenportal | Team D |
| `core`, `mart`, `qualitaet` | Kernschicht, Dimensionen und Fact Tables, Prüfungen | alle Teams |

Die Landezone enthält die Dateien so, wie die Systeme sie liefern, je Quelle
ein Ordner: `shop/bestellung/` und `shop/bestellposition/` (je 365
Tagesdateien), `crm/` (drei Vollabzüge), `pim/`, `lager/` (zwölf
Monatsdateien), `retoure/`, `referenz/` und `web/erstlieferung/` (73
Micro-Batches). Nachlieferungen des Stroms landen in `web/`.

## Vorgaben des Plattform-Teams

Verbindlich für alle Teams, damit vier Teilmodelle zusammenpassen:

| Gegenstand | Vorgabe |
|---|---|
| Namen | Tabellen und Spalten deutsch wie die Quellspalten und wie an Tag 7 (`dim_kunde`, `fakt_bestellung`, `kunde_sid`, `bestelltag`). Aliasse und CTEs in Abfragen englisch. |
| RAW | Fachspalten als Text, wie geliefert, ohne Bereinigung. Dazu je Zeile `quelldatei`, `zeilennummer`, `geladen_am`. |
| CORE | Typen explizit, Business Key eindeutig, nichts stillschweigend entfernen: Auffälliges wird gekennzeichnet. |
| Surrogate Key | `NUMBER` aus einer Sequenz je Dimension, stabil über alle Ladeläufe. |
| Platzhalter | Surrogate Key `-1`, Business Key und Texte `'UNBEKANNT'`, wie an Tag 7. |
| Gültigkeit | halboffen: `gueltig_ab <= Tag < gueltig_bis`, offenes Ende `9999-12-31`. |
| Zeit | Zeitstempel in UTC, der Tag wird in Europe/Zurich abgeleitet (Aufgabe 1.3). |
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

---

## Aufgabe 1.1: Bus Matrix

**Situation.** Bevor eine Zeile Code entsteht, muss feststehen, welcher
Prozess welche Dimension braucht. Eine Dimension, die zwei Teams verwenden,
muss bei beiden gleich aussehen; eine spätere Änderung am Schlüssel trifft
jede Fact Table, die sie verwendet.

**Frage.** Welche der sechs Dimensionen (`dim_datum`, `dim_artikel`,
`dim_kunde`, `dim_kanal`, `dim_lager`, `dim_grund`) braucht jede der vier
Fact Tables? Welche Dimension verlangt die meiste Abstimmung, und welches Team
hängt am stärksten von der Arbeit der anderen ab?

**Erwartet.** Ausgefüllte [Bus Matrix](vorlagen/bus-matrix_vorlage.md) mit
Spalten- und Zeilensummen, dazu zwei Sätze zur Auswertung.

## Aufgabe 1.2: Beschlüsse zur eigenen Dimension

**Situation.** Schlüsselformat und Platzhalter sind vorgegeben. Offen ist der
fachliche Teil: welche Attribute die Dimension führt und was bei einer Änderung
geschieht. Die Quellen liefern:

| Team | Dimension | Quelle | Spalten |
|---|---|---|---|
| A | `dim_kunde` | CRM, drei Vollabzüge (15.3., 15.7., 15.11.2025) | `kunde_id`, `name`, `email`, `alter`, `geschlecht`, `ort`, `plz`, `region`, `land`, `akquisitionskanal`, `segment`, `erfasst_am` |
| B | `dim_artikel` | PIM: Artikelstamm und Preishistorie | `artikel_id`, `bezeichnung`, `marke`, `kategorie`, `abteilung`, `listenpreis`, `einstandspreis`, `sku`, `lager_id`; Preishistorie mit `gueltig_ab`, `listenpreis` |
| C | `dim_lager` | `referenz/lager.csv` | `lager_id`, `bezeichnung`, `breitengrad`, `laengengrad` |
| D | `dim_grund` | `referenz/retourengrund.csv` | `grund_id`, `bezeichnung`, `obergruppe` |

Zwei Beobachtungen aus den Quellen: Zwischen zwei CRM-Abzügen wechselt bei
vielen Kunden das `segment`. Der `ort` fehlt in einzelnen Abzügen und ist im
nächsten Abzug wieder derselbe.

**Frage.** Welche Attribute nimmt Ihre Dimension auf, und welcher
Historisierungstyp gilt je Attribut (Type 1 überschreiben, Type 2 neue
Version)? Welche Spalten der Quelle bleiben bewusst draussen?

**Erwartet.** Eine Tabelle mit einer Zeile je Spalte der Quelle: aufnehmen
ja oder nein, Type, Begründung in einem Satz.

## Aufgabe 1.3: Ein Vorgang, zwei Kalendertage

**Situation.** Eine Kundin sieht am 1. März 2025 um 00.40 Uhr Schweizer Zeit
eine Jacke an und bestellt sie um 00.55 Uhr. Die beiden Systeme speichern:

| System | gespeicherter Zeitstempel |
|---|---|
| Shop-Backend, `bestelldatum` | `2025-03-01 00:55:00` (Lokalzeit) |
| Web-Tracking, `zeitpunkt_utc` | `2025-02-28T23:40:00Z` (UTC) |

**Frage.** Auf welchen Tag fallen Ansicht und Bestellung, wenn jedes Team das
Datum aus seinem eigenen Zeitstempel abschneidet? Was zeigt dann eine
Auswertung «Umsatz je Ansicht» für Februar und März? Schätzen Sie: Wie viele
der 58'110 Bestellungen fallen in UTC auf einen anderen Tag als in Lokalzeit,
Dutzende, Hunderte oder Tausende?

**Erwartet.** Zwei Kalendertage, eine Schätzung und ein Satz, wie die
Plattform den Tag festlegt.

## Aufgabe 1.4: Gemeinsame Werte

**Situation.** Shop und Web-Tracking liefern beide einen Kanal, aber nicht mit
denselben Werten:

| Quelle | Werte von `kanal` |
|---|---|
| Shop-Backend | Search, Organic, Facebook, Email, Display |
| Web-Tracking | Email, Adwords, YouTube, Facebook, Organic |

Das Plattform-Team hat `referenz/kanal.csv` mit den Spalten `kanal_id`,
`gefuehrt_von` und `bezeichnung` vorbereitet. Ausserdem tragen rund ein
Viertel der Ereignisse keine `kunde_id`: Der Besucher war nicht angemeldet.

**Frage.**
1. Search (Shop) und Adwords (Web) meinen beide bezahlte Suchanzeigen. Ein
   Satz in `dim_kanal` oder zwei?
2. Welchen Satz in `dim_kunde` erhält eine Ansicht ohne `kunde_id`? Denselben
   wie eine Bestellung, deren Kundennummer im CRM fehlt?

**Erwartet.** Zwei Entscheidungen mit je einem Satz Begründung.

## Aufgabe 1.5: Data Contract der eigenen Dimension

**Situation.** Team A entwirft `fakt_bestellung` gegen `dim_artikel`, bevor
Team B die Dimension fertig hat. Grundlage ist der Vertrag: Er hält die
Beschlüsse aus 1.2 so fest, dass andere sich darauf verlassen können.

**Frage.** Füllen Sie die [Vorlage](vorlagen/data-contract_vorlage.md) für
Ihre Dimension aus, Version 1.0. Nennen Sie je zwei Änderungen an Ihrer
Dimension, die für die anderen Teams brechend wären, und zwei verträgliche.

**Erwartet.** Vertrag als YAML, dazu vier Beispiele für Änderungen mit der
neuen Versionsnummer.

## Aufgabe 1.6: Reihenfolge beim Strom

**Situation.** Team B lädt den Ereignisstrom. Die Erstlieferung liegt schon in
der Landezone, drei Nachlieferungen folgen im Lauf des Tages. Fünf Anweisungen
stehen bereit, hier ungeordnet:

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

**Frage.** In welcher Reihenfolge laufen die Anweisungen? Was fehlt in der
Kernschicht, wenn B erst nach D ausgeführt wird? Was zeigt Review 1, wenn A
vergessen geht?

**Erwartet.** Eine Reihenfolge und zwei Sätze zu den Folgen.
