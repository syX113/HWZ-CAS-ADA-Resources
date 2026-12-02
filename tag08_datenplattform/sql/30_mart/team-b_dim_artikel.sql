-- Team B, Sprint 2b: dim_artikel, Slowly Changing Dimension Type 2
-- Format: Lücke im Gerüst | Richtzeit: 30 Minuten | Sozialform: im Team
-- Tipps und Lösung: Lösungen/tag08_datenplattform/sql/30_mart/team-b_dim_artikel.md
--
-- Objekt            mart.dim_artikel
-- Grain             eine Zeile je artikel_id und Gültigkeitszeitraum
-- Keys              artikel_sid aus mart.seq_artikel, Business Key artikel_id
-- Historisierung    nach Beschluss 1.2: Type 2 für ..., Type 1 für ...
-- Platzhalter       -1 UNBEKANNT
-- Kontrollwert      ein Satz je Preisstand und der Platzhalter (Abschnitt 4)
-- Kontext           Rolle TEAM_B, Warehouse WH_TEAM_B
-- Ladelauf          MERGE: bestehende Sätze behalten ihren Surrogate Key
-- Aufgabe           4.1 und 4.3 in sprint-2b_dimensionen.md; vier Lücken

USE DATABASE cas_ada;

CREATE SEQUENCE IF NOT EXISTS mart.seq_artikel START WITH 1 INCREMENT BY 1;

CREATE TABLE IF NOT EXISTS mart.dim_artikel (
  artikel_sid   NUMBER DEFAULT mart.seq_artikel.NEXTVAL,
  artikel_id    VARCHAR,
  bezeichnung   VARCHAR,
  marke         VARCHAR,
  kategorie     VARCHAR,
  abteilung     VARCHAR,
  listenpreis   NUMBER(10, 2),
  gueltig_ab    DATE,
  gueltig_bis   DATE,
  ist_aktuell   BOOLEAN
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
-- 2  Versionen aus der Preishistorie
--    Lücke 1: Beginn der nächsten Version desselben Artikels
--    Lücke 2: Ende der Version; die letzte bleibt offen bis 9999-12-31
--    Lücke 3: Wann ist eine Version die aktuelle?
--    Lücke 4: Key des MERGE
MERGE INTO mart.dim_artikel t
USING (
  WITH prices AS (
    SELECT artikel_id, gueltig_ab, listenpreis,
           /* Lücke 1 */ AS next_start
    FROM core.preishistorie
  )
  SELECT p.artikel_id, a.bezeichnung, a.marke, a.kategorie, a.abteilung, p.listenpreis,
         p.gueltig_ab,
         /* Lücke 2 */ AS gueltig_bis,
         /* Lücke 3 */ AS ist_aktuell
  FROM prices p
  JOIN core.artikel a ON a.artikel_id = p.artikel_id
) s
ON /* Lücke 4 */
WHEN MATCHED THEN UPDATE SET
  bezeichnung = s.bezeichnung, marke = s.marke, kategorie = s.kategorie,
  abteilung = s.abteilung, listenpreis = s.listenpreis,
  gueltig_bis = s.gueltig_bis, ist_aktuell = s.ist_aktuell
WHEN NOT MATCHED THEN INSERT
  (artikel_id, bezeichnung, marke, kategorie, abteilung, listenpreis,
   gueltig_ab, gueltig_bis, ist_aktuell)
VALUES
  (s.artikel_id, s.bezeichnung, s.marke, s.kategorie, s.abteilung, s.listenpreis,
   s.gueltig_ab, s.gueltig_bis, s.ist_aktuell);

-- ---------------------------------------------------------------
-- 3  Governance-Angaben, identisch mit dem Data Contract aus Aufgabe 1.5
COMMENT ON TABLE mart.dim_artikel IS $$
owner:            Team B
classification:   intern
source_lineage:   core.artikel, core.preishistorie
contract_version: 1.0
freshness_slo:    verfügbar bis 07.00 des Folgetags
$$;

-- ---------------------------------------------------------------
-- 4  Kontrolle: zweimal ausführen; Zeilen und höchster Key bleiben gleich
SELECT COUNT(*)                   AS row_count,
       COUNT_IF(ist_aktuell)      AS current_rows,
       COUNT_IF(NOT ist_aktuell)  AS closed_rows,
       MAX(artikel_sid)           AS highest_key
FROM mart.dim_artikel;

-- Gegenprobe zur Quelle: ein Satz je Preisstand plus Platzhalter
SELECT (SELECT COUNT(*) FROM core.preishistorie) + 1 AS expected_rows;
