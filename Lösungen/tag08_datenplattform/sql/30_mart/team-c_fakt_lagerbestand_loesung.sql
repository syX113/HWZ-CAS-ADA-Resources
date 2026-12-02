-- Lösung: Team C, Sprint 3: fakt_lagerbestand, Periodic Snapshot
-- Format: Lücke im Gerüst | Richtzeit: 40 Minuten | Sozialform: im Team
-- Aufgabe: tag08_datenplattform/sql/30_mart/team-c_fakt_lagerbestand.sql | Tipps und Begründung: Lösungen/tag08_datenplattform/sql/30_mart/team-c_fakt_lagerbestand.md
--
-- Objekt            mart.fakt_lagerbestand
-- Grain             eine Zeile je Tag, Artikel und Lager
-- Kennzahl          bestand: semi-additiv. Summierbar über Artikel und Lager,
--                   nicht über die Zeit. Über die Zeit: Stichtag oder
--                   Durchschnitt der Tagessummen über die Tage mit Daten.
-- Ladeschnitt       1.1.2026, 00.00 Uhr Europe/Zurich
-- Kontrollwert      1'782'501 Zeilen; Stichtag 31.12.2025: 79'024 Stück;
--                   durchschnittlicher Tagesbestand 69'543.73 (357 Tage)
-- Kontext           Rolle TEAM_C, Warehouse WH_TEAM_C
-- Ladelauf          Full Load. Fehlende Tage bleiben fehlend (core.bestand_tag).

USE DATABASE cas_ada;

CREATE OR REPLACE TABLE mart.fakt_lagerbestand AS
SELECT d.datum_sid,
       COALESCE(a.artikel_sid, -1)  AS artikel_sid,
       COALESCE(l.lager_sid, -1)    AS lager_sid,
       b.bestand
FROM core.bestand b
JOIN mart.dim_datum d         ON d.datum = b.datum
LEFT JOIN mart.dim_artikel a  ON a.artikel_id = b.artikel_id
                             AND b.datum >= a.gueltig_ab AND b.datum < a.gueltig_bis
LEFT JOIN mart.dim_lager l    ON l.lager_id = b.lager_id
WHERE b.datum < '2026-01-01'::DATE;

COMMENT ON TABLE mart.fakt_lagerbestand IS $$
owner:            Team C
classification:   intern
source_lineage:   core.bestand, mart.dim_datum, mart.dim_artikel, mart.dim_lager
contract_version: 1.0 (gegen dim_artikel 1.1, dim_lager 1.0, dim_datum 1.0)
freshness_slo:    verfügbar bis 07.00 des Folgetags
$$;

-- ---------------------------------------------------------------
-- 1  Grain eindeutig (0) und keine Platzhalter (0)
SELECT COUNT(*) - COUNT(DISTINCT datum_sid, artikel_sid, lager_sid) AS duplicate_grain,
       COUNT_IF(artikel_sid = -1 OR lager_sid = -1)                  AS placeholder_rows
FROM mart.fakt_lagerbestand;

-- ---------------------------------------------------------------
-- 2  Zulässig: Bestand zu einem Stichtag (79'024)
SELECT SUM(f.bestand) AS stock_on_day
FROM mart.fakt_lagerbestand f
JOIN mart.dim_datum d ON d.datum_sid = f.datum_sid
WHERE d.datum = '2025-12-31'::DATE;

-- ---------------------------------------------------------------
-- 3  Zulässig: durchschnittlicher Tagesbestand über die Tage mit Daten (69'543.73)
SELECT ROUND(AVG(daily_stock), 2) AS average_daily_stock
FROM (SELECT datum_sid, SUM(bestand) AS daily_stock
      FROM mart.fakt_lagerbestand
      GROUP BY datum_sid);

-- ---------------------------------------------------------------
-- 4  Unzulässig, zum Vergleich:
--    Summe über alle Zeilen, 24'827'111: addiert denselben Bestand 357-mal
--    Summe durch 365 Tage, 68'019.48: zählt acht fehlende Tage als Bestand 0
SELECT SUM(bestand)               AS meaningless_sum,
       ROUND(SUM(bestand) / 365, 2) AS wrong_average
FROM mart.fakt_lagerbestand;

-- ---------------------------------------------------------------
-- 5  Falle 1, Fan-out (Aufgabe 5.4, Meldung b): ohne Zeitraumbedingung trifft
--    jeder Tagesbestand jede Preisversion seines Artikels. 3'034'143 Zeilen
--    statt 1'782'501, Stichtag 134'569 statt 79'024. Die Grain-Prüfung meldet
--    0: Die Kopien tragen verschiedene artikel_sid und sind auf dem Grain
--    eindeutig. Erst der Vergleich von Zeilen und Summe mit CORE zeigt den
--    Fehler (Frage 3 von Review 3).
WITH fanned_out AS (
  SELECT d.datum_sid, d.datum, a.artikel_sid, b.lager_id, b.bestand
  FROM core.bestand b
  JOIN mart.dim_datum d         ON d.datum = b.datum
  LEFT JOIN mart.dim_artikel a  ON a.artikel_id = b.artikel_id
)
SELECT COUNT(*)                                                     AS row_count,
       COUNT(*) - COUNT(DISTINCT datum_sid, artikel_sid, lager_id)  AS duplicate_grain,
       SUM(IFF(datum = '2025-12-31'::DATE, bestand, 0))             AS stock_on_day
FROM fanned_out;
