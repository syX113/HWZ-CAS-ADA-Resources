-- Team C, Sprint 2a: Tagesbestände typisieren, fehlende Tage kennzeichnen
-- Format: Lücke im Gerüst | Richtzeit: 30 Minuten | Sozialform: im Team
-- Tipps und Lösung: Lösungen/tag08_datenplattform/sql/20_core/team-c_bestand.md
--
-- Objekte           core.bestand, core.bestand_tag, core.lager
-- Grain             je Tag, Artikel und Lager; je Kalendertag; je Lager
-- Kontrollwert      Zeilen wie in RAW; 365 Kalendertage
-- Ladeschnitt       1.1.2026, 00.00 Uhr Europe/Zurich (alle Tage liegen davor)
-- Kontext           Rolle TEAM_C, Warehouse WH_TEAM_C
-- Ladelauf          Full Load aus RAW
-- Aufgabe           3.1 in sprint-2a_core-layer.md; drei Lücken

USE DATABASE cas_ada;

-- ---------------------------------------------------------------
-- 1  Bestand: ein Tagesstand (Snapshot) je Artikel und Lager
CREATE OR REPLACE TABLE core.bestand AS
SELECT TO_DATE(datum)            AS datum,
       artikel_id,
       lager_id,
       CAST(bestand AS INTEGER)  AS bestand,
       quelldatei
FROM raw_lager.bestand;

-- ---------------------------------------------------------------
-- 2  Ein Tag ohne Lieferung: Bestand null, Stand des Vortags oder unbekannt?
--    Beschluss der Plattform: kennzeichnen, nicht fortschreiben.
--    Lücke 1: Mit welchem Join erscheinen auch die Tage ohne Bestand?
--    Lücke 2: Wann ist ein Tag fehlend? Achtung: COUNT(*) zählt auch die
--             Zeile, die der Join für einen leeren Tag erzeugt.
CREATE OR REPLACE TABLE core.bestand_tag AS
SELECT d.datum,
       COUNT(b.datum)       AS zeilen,
       /* Lücke 2 */        AS ist_fehlend
FROM mart.dim_datum d
/* Lücke 1 */ core.bestand b ON b.datum = d.datum
GROUP BY d.datum;

-- ---------------------------------------------------------------
-- 3  Verteilzentren mit Koordinaten
CREATE OR REPLACE TABLE core.lager AS
SELECT lager_id,
       bezeichnung,
       CAST(breitengrad AS NUMBER(9, 6)) AS breitengrad,
       CAST(laengengrad AS NUMBER(9, 6)) AS laengengrad
FROM raw_lager.lager;

-- ---------------------------------------------------------------
-- 4  Governance-Angaben
--    Lücke 3: source_lineage von core.bestand_tag. Aus welchen Objekten
--             entsteht die Tabelle?
COMMENT ON TABLE core.bestand IS $$
owner:            Team C
classification:   intern
source_lineage:   raw_lager.bestand
contract_version: 1.0
freshness_slo:    Tagesstand des Vortags, verfügbar bis 04.00
$$;
COMMENT ON TABLE core.bestand_tag IS $$
owner:            Team C
classification:   intern
source_lineage:   /* Lücke 3 */
contract_version: 1.0
freshness_slo:    wie core.bestand
$$;
COMMENT ON TABLE core.lager IS $$
owner:            Team C
classification:   intern
source_lineage:   raw_lager.lager
contract_version: 1.0
freshness_slo:    bei Änderung, verfügbar am Folgetag
$$;

-- ---------------------------------------------------------------
-- 5  Assertions: Grain eindeutig, keine negativen Bestände (je 0)
SELECT COUNT(*) - COUNT(DISTINCT datum, artikel_id, lager_id) AS duplicate_keys,
       COUNT_IF(bestand < 0)                                   AS negative_stock
FROM core.bestand;

-- Fehlende Tage
SELECT datum FROM core.bestand_tag WHERE ist_fehlend ORDER BY datum;

-- Frage: Wie viele Zeilen hätte core.bestand, wenn jeder fehlende Tag mit
-- dem Stand des Vortags fortgeschrieben würde? Die Zahl der Artikel hilft:
SELECT COUNT(DISTINCT artikel_id) AS stocked_articles,
       COUNT(*) / COUNT(DISTINCT datum) AS rows_per_day
FROM core.bestand;
