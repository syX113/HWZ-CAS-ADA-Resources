-- Lösung: Team D, Sprint 3: fakt_retoure
-- Format: Lücke im Gerüst | Richtzeit: 40 Minuten | Sozialform: im Team
-- Aufgabe: tag08_datenplattform/sql/30_mart/team-d_fakt_retoure.sql | Tipps und Begründung: Lösungen/tag08_datenplattform/sql/30_mart/team-d_fakt_retoure.md
--
-- Objekt            mart.fakt_retoure
-- Grain             eine Zeile je Retoure (retoure_id als Degenerate
--                   Dimension). Dimensionen: Tag, Kunde, Artikel, Grund, Lager.
-- Kennzahlen        menge, retourwert: additiv
-- Ladeschnitt       1.1.2026, 00.00 Uhr Europe/Zurich, auf retourdatum
-- Kontrollwert      8'357 Zeilen, retourwert 509'254.25; 158 Zeilen mit
--                   kunde_sid -1. Ohne Ladeschnitt wären es 8'581 und 523'656.97.
-- Kontext           Rolle TEAM_D, Warehouse WH_TEAM_D
-- Ladelauf          Full Load

USE DATABASE cas_ada;

CREATE OR REPLACE TABLE mart.fakt_retoure AS
SELECT d.datum_sid,
       COALESCE(k.kunde_sid, -1)    AS kunde_sid,
       COALESCE(a.artikel_sid, -1)  AS artikel_sid,
       COALESCE(g.grund_sid, -1)    AS grund_sid,
       COALESCE(l.lager_sid, -1)    AS lager_sid,
       r.retoure_id,                                -- Degenerate Dimension
       r.bestell_id,                                -- Bezug zur Bestellung, 53 ohne Treffer
       r.menge,
       r.retourwert
FROM core.retoure r
JOIN mart.dim_datum d         ON d.datum = r.retourdatum
LEFT JOIN mart.dim_kunde k    ON k.kunde_id = r.kunde_id
                             AND r.retourdatum >= k.gueltig_ab AND r.retourdatum < k.gueltig_bis
LEFT JOIN mart.dim_artikel a  ON a.artikel_id = r.artikel_id
                             AND r.retourdatum >= a.gueltig_ab AND r.retourdatum < a.gueltig_bis
LEFT JOIN mart.dim_grund g    ON g.grund_id = r.grund_id
LEFT JOIN mart.dim_lager l    ON l.lager_id = r.lager_id
WHERE r.retourdatum < '2026-01-01'::DATE;
-- Die Bedingung ist zusätzlich durch dim_datum gesichert: Tage nach dem
-- 31.12.2025 haben dort keinen Satz. Genannt wird sie trotzdem, damit der
-- Ladeschnitt nicht von einer Eigenschaft des Kalenders abhängt.

COMMENT ON TABLE mart.fakt_retoure IS $$
owner:            Team D
classification:   vertraulich
source_lineage:   core.retoure, mart.dim_datum, mart.dim_kunde, mart.dim_artikel,
                  mart.dim_grund, mart.dim_lager
contract_version: 1.0 (gegen dim_kunde 1.0, dim_artikel 1.1, dim_grund 1.0, dim_lager 1.0)
freshness_slo:    verfügbar bis 07.00 des Folgetags
$$;

-- ---------------------------------------------------------------
-- 1  Grain eindeutig (0)
SELECT COUNT(*) - COUNT(DISTINCT retoure_id) AS duplicate_grain FROM mart.fakt_retoure;

-- ---------------------------------------------------------------
-- 2  Vollständigkeit gegen CORE: 8'581 Retouren, davon 224 nach dem Ladeschnitt
SELECT (SELECT COUNT(*) FROM core.retoure)                               AS core_rows,
       (SELECT COUNT(*) FROM core.retoure WHERE ist_nach_ladeschnitt)    AS after_cutoff,
       (SELECT COUNT(*) FROM mart.fakt_retoure)                          AS fact_rows,       -- 8'357
       (SELECT SUM(retourwert) FROM mart.fakt_retoure)                   AS fact_value;      -- 509'254.25

-- ---------------------------------------------------------------
-- 3  Platzhalter: 158 Zeilen mit kunde_sid -1 (Kundennummer ohne Stammsatz)
SELECT COUNT_IF(kunde_sid = -1)    AS unknown_customer_rows,
       COUNT_IF(artikel_sid = -1)  AS unknown_article_rows,
       COUNT_IF(grund_sid = -1)    AS unknown_reason_rows,
       COUNT_IF(lager_sid = -1)    AS unknown_warehouse_rows
FROM mart.fakt_retoure;

-- ---------------------------------------------------------------
-- 4  Falle 1, Fan-out: ohne Zeitraumbedingung 871'075.48 statt 509'254.25
SELECT SUM(r.retourwert) AS inflated_value
FROM core.retoure r
JOIN mart.dim_artikel a ON a.artikel_id = r.artikel_id
WHERE r.retourdatum < '2026-01-01'::DATE;
