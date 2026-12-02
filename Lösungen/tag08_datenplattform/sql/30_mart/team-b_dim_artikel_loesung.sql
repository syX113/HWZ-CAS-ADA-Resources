-- Lösung: Team B, Sprint 2b: dim_artikel, Slowly Changing Dimension Type 2 auf listenpreis
-- Format: Lücke im Gerüst | Richtzeit: 30 Minuten | Sozialform: im Team
-- Aufgabe: tag08_datenplattform/sql/30_mart/team-b_dim_artikel.sql | Tipps und Begründung: Lösungen/tag08_datenplattform/sql/30_mart/team-b_dim_artikel.md
--
-- Objekt            mart.dim_artikel
-- Grain             eine Zeile je artikel_id und Gültigkeitszeitraum
-- Keys              artikel_sid aus mart.seq_artikel, Business Key artikel_id
-- Historisierung    Type 2: listenpreis (aus der Preishistorie).
--                   Type 1: bezeichnung, marke, kategorie, abteilung.
-- Platzhalter       -1 UNBEKANNT; dazu Inferred Members aus dem Event Stream (Sprint 3)
-- Kontrollwert      nach Sprint 2b 49'430 Sätze, davon 29'121 aktuell;
--                   nach Sprint 3 mit 2 Inferred Members 49'432 und 29'123
-- Kontext           Rolle TEAM_B, Warehouse WH_TEAM_B
-- Stand             Ende Tag 8, Data Contract 1.1: Sprint 3 hat ist_inferred ergänzt.
--                   In Sprint 2b (Data Contract 1.0) fehlt die Spalte noch.

USE DATABASE cas_ada;

CREATE SEQUENCE IF NOT EXISTS mart.seq_artikel START WITH 1 INCREMENT BY 1;

CREATE TABLE IF NOT EXISTS mart.dim_artikel (
  artikel_sid   NUMBER DEFAULT mart.seq_artikel.NEXTVAL,  -- Surrogate Key
  artikel_id    VARCHAR,          -- Business Key
  bezeichnung   VARCHAR,          -- Type 1
  marke         VARCHAR,          -- Type 1
  kategorie     VARCHAR,          -- Type 1, 60 Artikel ohne Kategorie
  abteilung     VARCHAR,          -- Type 1
  listenpreis   NUMBER(10, 2),    -- Type 2
  gueltig_ab    DATE,
  gueltig_bis   DATE,
  ist_aktuell   BOOLEAN,
  ist_inferred  BOOLEAN DEFAULT FALSE   -- seit Data Contract 1.1
);

-- ---------------------------------------------------------------
-- 1  Platzhalter
MERGE INTO mart.dim_artikel t
USING (SELECT -1 AS artikel_sid, 'UNBEKANNT' AS artikel_id, 'UNBEKANNT' AS bezeichnung,
              'UNBEKANNT' AS marke, 'UNBEKANNT' AS kategorie, 'UNBEKANNT' AS abteilung) s
ON t.artikel_sid = s.artikel_sid
WHEN NOT MATCHED THEN INSERT (artikel_sid, artikel_id, bezeichnung, marke, kategorie, abteilung,
                              gueltig_ab, gueltig_bis, ist_aktuell)
  VALUES (s.artikel_sid, s.artikel_id, s.bezeichnung, s.marke, s.kategorie, s.abteilung,
          '1900-01-01'::DATE, '9999-12-31'::DATE, TRUE);

-- ---------------------------------------------------------------
-- 2  Versionen aus der Preishistorie: Das Ende einer Version ist der Beginn
--    der nächsten (LEAD). MERGE auf artikel_id und gueltig_ab. Trifft der
--    MERGE einen Inferred Member, ersetzen die Werte aus dem PIM die
--    vorläufigen Angaben; der Surrogate Key und damit die Facts bleiben.
MERGE INTO mart.dim_artikel t
USING (
  WITH prices AS (
    SELECT artikel_id, gueltig_ab, listenpreis,
           LEAD(gueltig_ab) OVER (PARTITION BY artikel_id ORDER BY gueltig_ab) AS next_start
    FROM core.preishistorie
  )
  SELECT p.artikel_id, a.bezeichnung, a.marke, a.kategorie, a.abteilung, p.listenpreis,
         p.gueltig_ab,
         COALESCE(p.next_start, '9999-12-31'::DATE) AS gueltig_bis,
         p.next_start IS NULL                        AS ist_aktuell
  FROM prices p
  JOIN core.artikel a ON a.artikel_id = p.artikel_id
) s
ON t.artikel_id = s.artikel_id AND t.gueltig_ab = s.gueltig_ab
WHEN MATCHED THEN UPDATE SET
  bezeichnung = s.bezeichnung, marke = s.marke, kategorie = s.kategorie,
  abteilung = s.abteilung, listenpreis = s.listenpreis,
  gueltig_bis = s.gueltig_bis, ist_aktuell = s.ist_aktuell, ist_inferred = FALSE
WHEN NOT MATCHED THEN INSERT
  (artikel_id, bezeichnung, marke, kategorie, abteilung, listenpreis,
   gueltig_ab, gueltig_bis, ist_aktuell)
VALUES
  (s.artikel_id, s.bezeichnung, s.marke, s.kategorie, s.abteilung, s.listenpreis,
   s.gueltig_ab, s.gueltig_bis, s.ist_aktuell);

-- ---------------------------------------------------------------
-- 3  Governance-Angaben, identisch mit dem Data Contract (vertraege/dim_artikel.yml)
COMMENT ON TABLE mart.dim_artikel IS $$
owner:            Team B
classification:   intern
source_lineage:   core.artikel, core.preishistorie
contract_version: 1.1
freshness_slo:    verfügbar bis 07.00 des Folgetags
$$;

-- ---------------------------------------------------------------
-- 4  Kontrolle: 49'430 / 29'121 / 20'309 nach Sprint 2b
SELECT COUNT(*)                   AS row_count,
       COUNT_IF(ist_aktuell)      AS current_rows,
       COUNT_IF(NOT ist_aktuell)  AS closed_rows,
       COUNT_IF(ist_inferred)     AS inferred_rows,    -- 0 nach Sprint 2b, 2 nach Sprint 3
       MAX(artikel_sid)           AS highest_key
FROM mart.dim_artikel;

-- Gegenprobe zur Quelle: ein Satz je Preisstand plus Platzhalter
SELECT (SELECT COUNT(*) FROM core.preishistorie) + 1 AS expected_rows;   -- 49'430
