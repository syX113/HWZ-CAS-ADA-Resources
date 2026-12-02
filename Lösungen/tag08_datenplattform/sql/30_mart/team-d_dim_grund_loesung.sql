-- Lösung: Team D, Sprint 2b: dim_grund, ohne Historisierung
-- Format: Lücke im Gerüst | Richtzeit: 30 Minuten | Sozialform: im Team
-- Aufgabe: tag08_datenplattform/sql/30_mart/team-d_dim_grund.sql | Tipps und Begründung: Lösungen/tag08_datenplattform/sql/30_mart/team-d_dim_grund.md
--
-- Objekt            mart.dim_grund
-- Grain             eine Zeile je Retourengrund
-- Keys              grund_sid aus mart.seq_grund, Business Key grund_id
-- Historisierung    Type 1
-- Platzhalter       -1 unbekannt
-- Kontrollwert      7 Sätze (6 Gründe und Platzhalter); G1 mit Umlaut und Eszett
-- Kontext           Rolle TEAM_D, Warehouse WH_TEAM_D

USE DATABASE cas_ada;

CREATE SEQUENCE IF NOT EXISTS mart.seq_grund START WITH 1 INCREMENT BY 1;

CREATE TABLE IF NOT EXISTS mart.dim_grund (
  grund_sid    NUMBER DEFAULT mart.seq_grund.NEXTVAL,
  grund_id     VARCHAR,
  bezeichnung  VARCHAR,
  obergruppe   VARCHAR
);

MERGE INTO mart.dim_grund t
USING (SELECT -1 AS grund_sid, 'UNBEKANNT' AS grund_id, 'UNBEKANNT' AS bezeichnung,
              'UNBEKANNT' AS obergruppe) s
ON t.grund_sid = s.grund_sid
WHEN NOT MATCHED THEN INSERT (grund_sid, grund_id, bezeichnung, obergruppe)
  VALUES (s.grund_sid, s.grund_id, s.bezeichnung, s.obergruppe);

MERGE INTO mart.dim_grund t
USING core.retourengrund s
ON t.grund_id = s.grund_id
WHEN MATCHED THEN UPDATE SET bezeichnung = s.bezeichnung, obergruppe = s.obergruppe
WHEN NOT MATCHED THEN INSERT (grund_id, bezeichnung, obergruppe)
  VALUES (s.grund_id, s.bezeichnung, s.obergruppe);

COMMENT ON TABLE mart.dim_grund IS $$
owner:            Team D
classification:   intern
source_lineage:   core.retourengrund
contract_version: 1.0
freshness_slo:    bei Änderung, verfügbar am Folgetag
$$;

-- ---------------------------------------------------------------
-- Kontrolle: 7 Sätze; jede grund_id der Retouren findet ihren Satz (0)
SELECT (SELECT COUNT(*) FROM mart.dim_grund) AS row_count,
       (SELECT COUNT(*) FROM core.retoure r
         WHERE NOT EXISTS (SELECT 1 FROM mart.dim_grund d WHERE d.grund_id = r.grund_id)) AS returns_without_reason;
SELECT grund_sid, grund_id, bezeichnung, obergruppe FROM mart.dim_grund ORDER BY grund_sid;
