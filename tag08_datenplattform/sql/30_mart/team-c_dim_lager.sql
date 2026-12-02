-- Team C, Sprint 2b: dim_lager, ohne Historisierung
-- Format: Lücke im Gerüst | Richtzeit: 30 Minuten | Sozialform: im Team
-- Tipps und Lösung: Lösungen/tag08_datenplattform/sql/30_mart/team-c_dim_lager.md
--
-- Objekt            mart.dim_lager
-- Grain             eine Zeile je Verteilzentrum
-- Keys              lager_sid aus mart.seq_lager, Business Key lager_id
-- Historisierung    Type 1: Eine neue Bezeichnung überschreibt die alte.
-- Platzhalter       -1 UNBEKANNT
-- Kontrollwert      Verteilzentren und Platzhalter (Abschnitt 3)
-- Kontext           Rolle TEAM_C, Warehouse WH_TEAM_C
-- Aufgabe           4.1 in sprint-2b_dimensionen.md; drei Lücken

USE DATABASE cas_ada;

CREATE SEQUENCE IF NOT EXISTS mart.seq_lager START WITH 1 INCREMENT BY 1;

CREATE TABLE IF NOT EXISTS mart.dim_lager (
  lager_sid     NUMBER DEFAULT mart.seq_lager.NEXTVAL,
  lager_id      VARCHAR,
  bezeichnung   VARCHAR,
  breitengrad   NUMBER(9, 6),
  laengengrad   NUMBER(9, 6)
);

-- ---------------------------------------------------------------
-- 1  Platzhalter. Lücke 1: Werte nach der Vorgabe des Plattform-Teams
MERGE INTO mart.dim_lager t
USING (SELECT /* Lücke 1 */) s
ON t.lager_sid = s.lager_sid
WHEN NOT MATCHED THEN INSERT (lager_sid, lager_id, bezeichnung)
  VALUES (s.lager_sid, s.lager_id, s.bezeichnung);

-- ---------------------------------------------------------------
-- 2  Verteilzentren. Lücke 2: Key des MERGE.
--    Lücke 3: Was geschieht bei Type 1, wenn ein Verteilzentrum umbenannt wird?
MERGE INTO mart.dim_lager t
USING core.lager s
ON /* Lücke 2 */
WHEN MATCHED THEN UPDATE SET /* Lücke 3 */
WHEN NOT MATCHED THEN INSERT (lager_id, bezeichnung, breitengrad, laengengrad)
  VALUES (s.lager_id, s.bezeichnung, s.breitengrad, s.laengengrad);

COMMENT ON TABLE mart.dim_lager IS $$
owner:            Team C
classification:   intern
source_lineage:   core.lager
contract_version: 1.0
freshness_slo:    bei Änderung, verfügbar am Folgetag
$$;

-- ---------------------------------------------------------------
-- 3  Kontrolle: Sätze; jede lager_id aus Bestand und Retouren findet ihren Satz
SELECT (SELECT COUNT(*) FROM mart.dim_lager) AS row_count,
       (SELECT COUNT(DISTINCT b.lager_id) FROM core.bestand b
         WHERE NOT EXISTS (SELECT 1 FROM mart.dim_lager d WHERE d.lager_id = b.lager_id)) AS unknown_in_stock,
       (SELECT COUNT(DISTINCT r.lager_id) FROM core.retoure r
         WHERE NOT EXISTS (SELECT 1 FROM mart.dim_lager d WHERE d.lager_id = r.lager_id)) AS unknown_in_returns;
