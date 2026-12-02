-- Team C, Sprint 3: fakt_lagerbestand, Periodic Snapshot
-- Format: Lücke im Gerüst | Richtzeit: 40 Minuten | Sozialform: im Team
-- Tipps und Lösung: Lösungen/tag08_datenplattform/sql/30_mart/team-c_fakt_lagerbestand.md
--
-- Objekt            mart.fakt_lagerbestand
-- Grain             eine Zeile je Tag, Artikel und Lager
-- Kennzahl          bestand: /* Lücke 3 */
-- Ladeschnitt       1.1.2026, 00.00 Uhr Europe/Zurich
-- Kontrollwert      Zeilen wie core.bestand; keine Platzhalter (Abschnitt 1)
-- Kontext           Rolle TEAM_C, Warehouse WH_TEAM_C
-- Ladelauf          Full Load. Fehlende Tage bleiben fehlend (core.bestand_tag).
-- Aufgabe           5.1, 5.3 und 5.4 in sprint-3_fact-tables.md; fünf Lücken

USE DATABASE cas_ada;

-- Lücke 1: Artikelversion, die am Bestandstag galt (halboffener Zeitraum)
-- Lücke 2: Ladeschnitt
CREATE OR REPLACE TABLE mart.fakt_lagerbestand AS
SELECT d.datum_sid,
       COALESCE(a.artikel_sid, -1)  AS artikel_sid,
       COALESCE(l.lager_sid, -1)    AS lager_sid,
       b.bestand
FROM core.bestand b
JOIN mart.dim_datum d         ON d.datum = b.datum
LEFT JOIN mart.dim_artikel a  ON a.artikel_id = b.artikel_id
                             AND /* Lücke 1 */
LEFT JOIN mart.dim_lager l    ON l.lager_id = b.lager_id
WHERE /* Lücke 2 */;

COMMENT ON TABLE mart.fakt_lagerbestand IS $$
owner:            Team C
classification:   intern
source_lineage:   core.bestand, mart.dim_datum, mart.dim_artikel, mart.dim_lager
contract_version: 1.0 (gegen dim_artikel 1.1, dim_lager 1.0, dim_datum 1.0)
freshness_slo:    verfügbar bis 07.00 des Folgetags
$$;

-- Lücke 3 (im Kopf): Kennzahlenart von bestand. Additiv, semi-additiv oder
-- nicht additiv? Über welche Dimension darf nicht summiert werden?

-- ---------------------------------------------------------------
-- 1  Grain eindeutig (0) und keine Platzhalter (0)
SELECT COUNT(*) - COUNT(DISTINCT datum_sid, artikel_sid, lager_sid) AS duplicate_grain,
       COUNT_IF(artikel_sid = -1 OR lager_sid = -1)                  AS placeholder_rows
FROM mart.fakt_lagerbestand;

-- ---------------------------------------------------------------
-- 2  Bestand zu einem Stichtag. Lücke 4: Welcher Tag beantwortet die Frage
--    nach dem Jahresende?
SELECT SUM(f.bestand) AS stock_on_day
FROM mart.fakt_lagerbestand f
JOIN mart.dim_datum d ON d.datum_sid = f.datum_sid
WHERE /* Lücke 4 */;

-- ---------------------------------------------------------------
-- 3  Durchschnittlicher Tagesbestand. Lücke 5: Zuerst je Tag summieren:
--    Wonach wird gruppiert? Über wie viele Tage mittelt AVG dann?
SELECT ROUND(AVG(daily_stock), 2) AS average_daily_stock
FROM (SELECT datum_sid, SUM(bestand) AS daily_stock
      FROM mart.fakt_lagerbestand
      GROUP BY /* Lücke 5 */);

-- ---------------------------------------------------------------
-- 4  Zum Vergleich (Aufgabe 5.3): Was bedeuten diese beiden Zahlen?
SELECT SUM(bestand)                 AS meaningless_sum,
       ROUND(SUM(bestand) / 365, 2) AS wrong_average
FROM mart.fakt_lagerbestand;

-- ---------------------------------------------------------------
-- 5  Falle Fan-out (Aufgabe 5.4, Meldung b): derselbe Anschluss an
--    dim_artikel ohne Zeitraumbedingung. Was meldet die Grain-Prüfung, was
--    der Stichtag? Warum fällt der Fehler bei Frage 2 von Review 3 nicht auf?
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
