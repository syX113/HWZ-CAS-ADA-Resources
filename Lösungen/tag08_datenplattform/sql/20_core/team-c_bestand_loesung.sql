-- Lösung: Team C, Sprint 2a: Tagesbestände typisieren, fehlende Tage kennzeichnen
-- Format: Lücke im Gerüst | Richtzeit: 30 Minuten | Sozialform: im Team
-- Aufgabe: tag08_datenplattform/sql/20_core/team-c_bestand.sql | Tipps und Begründung: Lösungen/tag08_datenplattform/sql/20_core/team-c_bestand.md
--
-- Objekte           core.bestand, core.bestand_tag, core.lager
-- Grain             je Tag, Artikel und Lager; je Kalendertag; je Lager
-- Kontrollwert      1'782'501 Bestandszeilen; 365 Kalendertage, davon 8 ohne
--                   Daten; 10 Verteilzentren
-- Ladeschnitt       1.1.2026, 00.00 Uhr Europe/Zurich (alle Tage liegen davor)
-- Kontext           Rolle TEAM_C, Warehouse WH_TEAM_C
-- Ladelauf          Full Load aus RAW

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
-- 2  Ein fehlender Tag ist kein Bestand null und auch nicht der Stand des
--    Vortags. Beschluss: kennzeichnen, nicht fortschreiben. Fortschreiben
--    ergäbe 365 x 4'993 = 1'822'445 Zeilen, davon 39'944 erfunden.
CREATE OR REPLACE TABLE core.bestand_tag AS
SELECT d.datum,
       COUNT(b.datum)       AS zeilen,
       COUNT(b.datum) = 0   AS ist_fehlend
FROM mart.dim_datum d
LEFT JOIN core.bestand b ON b.datum = d.datum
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
source_lineage:   core.bestand, mart.dim_datum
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
-- 5  Assertions: Grain eindeutig (0), keine negativen Bestände (0)
SELECT COUNT(*) - COUNT(DISTINCT datum, artikel_id, lager_id) AS duplicate_keys,
       COUNT_IF(bestand < 0)                                   AS negative_stock
FROM core.bestand;

-- Fehlende Tage: 3.2., 4.2., 17.3., 6.4., 20.7., 9.9., 24.11., 8.12.
SELECT datum FROM core.bestand_tag WHERE ist_fehlend ORDER BY datum;

-- Wie viele Artikel führt das Lager? 4'993, und je Tag mit Daten genau 4'993
-- Zeilen: Fortschreiben ergäbe 365 x 4'993 = 1'822'445 Zeilen.
SELECT COUNT(DISTINCT artikel_id)        AS stocked_articles,
       COUNT(*) / COUNT(DISTINCT datum)  AS rows_per_day
FROM core.bestand;
