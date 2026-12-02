-- Team D, Sprint 3: fakt_retoure
-- Format: Lücke im Gerüst | Richtzeit: 40 Minuten | Sozialform: im Team
-- Tipps und Lösung: Lösungen/tag08_datenplattform/sql/30_mart/team-d_fakt_retoure.md
--
-- Objekt            mart.fakt_retoure
-- Grain             eine Zeile je Retoure (retoure_id als Degenerate
--                   Dimension). Dimensionen: Tag, Kunde, Artikel, Grund, Lager.
-- Kennzahlen        menge, retourwert: additiv
-- Ladeschnitt       1.1.2026, 00.00 Uhr Europe/Zurich, auf retourdatum
-- Kontrollwert      Retouren in CORE ohne die nach dem Ladeschnitt (Abschnitt 2)
-- Kontext           Rolle TEAM_D, Warehouse WH_TEAM_D
-- Ladelauf          Full Load
-- Aufgabe           5.1 in sprint-3_fact-tables.md; vier Lücken

USE DATABASE cas_ada;

-- Lücke 1: Kundenversion, die am Retourentag galt (halboffener Zeitraum)
-- Lücke 2: Artikelversion, die am Retourentag galt
-- Lücke 3: Ladeschnitt. dim_datum endet am 31.12.2025, spätere Retouren fallen
--          beim Join ohnehin weg. Warum gehört die Bedingung trotzdem hierher?
CREATE OR REPLACE TABLE mart.fakt_retoure AS
SELECT d.datum_sid,
       COALESCE(k.kunde_sid, -1)    AS kunde_sid,
       COALESCE(a.artikel_sid, -1)  AS artikel_sid,
       COALESCE(g.grund_sid, -1)    AS grund_sid,
       COALESCE(l.lager_sid, -1)    AS lager_sid,
       r.retoure_id,                                -- Degenerate Dimension
       r.bestell_id,                                -- Bezug zur Bestellung
       r.menge,
       r.retourwert
FROM core.retoure r
JOIN mart.dim_datum d         ON d.datum = r.retourdatum
LEFT JOIN mart.dim_kunde k    ON k.kunde_id = r.kunde_id
                             AND /* Lücke 1 */
LEFT JOIN mart.dim_artikel a  ON a.artikel_id = r.artikel_id
                             AND /* Lücke 2 */
LEFT JOIN mart.dim_grund g    ON g.grund_id = r.grund_id
LEFT JOIN mart.dim_lager l    ON l.lager_id = r.lager_id
WHERE /* Lücke 3 */;

-- Lücke 4: classification. Welcher Beitrag ist am strengsten eingestuft?
COMMENT ON TABLE mart.fakt_retoure IS $$
owner:            Team D
classification:   /* Lücke 4 */
source_lineage:   core.retoure, mart.dim_datum, mart.dim_kunde, mart.dim_artikel,
                  mart.dim_grund, mart.dim_lager
contract_version: 1.0 (gegen dim_kunde 1.0, dim_artikel 1.1, dim_grund 1.0, dim_lager 1.0)
freshness_slo:    verfügbar bis 07.00 des Folgetags
$$;

-- ---------------------------------------------------------------
-- 1  Grain eindeutig (0)
SELECT COUNT(*) - COUNT(DISTINCT retoure_id) AS duplicate_grain FROM mart.fakt_retoure;

-- ---------------------------------------------------------------
-- 2  Vollständigkeit gegen CORE: Wie viele Retouren liegen nach dem
--    Ladeschnitt, und geht die Rechnung auf? (Aufgabe 5.4, Meldung a)
SELECT (SELECT COUNT(*) FROM core.retoure)                               AS core_rows,
       (SELECT COUNT(*) FROM core.retoure WHERE ist_nach_ladeschnitt)    AS after_cutoff,
       (SELECT COUNT(*) FROM mart.fakt_retoure)                          AS fact_rows,
       (SELECT SUM(retourwert) FROM mart.fakt_retoure)                   AS fact_value;

-- ---------------------------------------------------------------
-- 3  Platzhalter: Welche Dimension hat Zeilen mit -1, und warum?
SELECT COUNT_IF(kunde_sid = -1)    AS unknown_customer_rows,
       COUNT_IF(artikel_sid = -1)  AS unknown_article_rows,
       COUNT_IF(grund_sid = -1)    AS unknown_reason_rows,
       COUNT_IF(lager_sid = -1)    AS unknown_warehouse_rows
FROM mart.fakt_retoure;

-- ---------------------------------------------------------------
-- 4  Falle Fan-out: Anschluss an dim_artikel ohne Zeitraumbedingung. Um wie
--    viel wächst der Retourwert?
SELECT SUM(r.retourwert) AS inflated_value
FROM core.retoure r
JOIN mart.dim_artikel a ON a.artikel_id = r.artikel_id
WHERE r.retourdatum < '2026-01-01'::DATE;
