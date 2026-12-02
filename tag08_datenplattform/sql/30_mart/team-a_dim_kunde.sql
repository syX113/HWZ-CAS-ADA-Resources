-- Team A, Sprint 2b: dim_kunde, Slowly Changing Dimension Type 2
-- Format: Lücke im Gerüst | Richtzeit: 30 Minuten | Sozialform: im Team
-- Tipps und Lösung: Lösungen/tag08_datenplattform/sql/30_mart/team-a_dim_kunde.md
--
-- Objekt            mart.dim_kunde
-- Grain             eine Zeile je Kunde und Gültigkeitszeitraum
-- Keys              kunde_sid aus mart.seq_kunde, Business Key kunde_id
-- Historisierung    nach Beschluss 1.2: Type 2 für ..., Type 1 für ...
-- Platzhalter       -1 UNBEKANNT (Kundennummer ohne Stammsatz),
--                   -2 NICHT_ANGEMELDET (Event ohne kunde_id)
-- Kontrollwert      Sätze und aktuelle Sätze nach zwei Läufen gleich (Abschnitt 4)
-- Kontext           Rolle TEAM_A, Warehouse WH_TEAM_A
-- Ladelauf          MERGE: bestehende Sätze behalten ihren Surrogate Key
-- Aufgabe           4.1 und 4.2 in sprint-2b_dimensionen.md; fünf Lücken

USE DATABASE cas_ada;

CREATE SEQUENCE IF NOT EXISTS mart.seq_kunde START WITH 1 INCREMENT BY 1;

-- Lücke 1: Woher kommt kunde_sid, wenn ein INSERT keinen Wert angibt?
CREATE TABLE IF NOT EXISTS mart.dim_kunde (
  kunde_sid          NUMBER DEFAULT /* Lücke 1 */,
  kunde_id           VARCHAR,
  geschlecht         VARCHAR,
  alter_jahre        NUMBER,
  ort                VARCHAR,
  region             VARCHAR,
  land               VARCHAR,
  akquisitionskanal  VARCHAR,
  segment            VARCHAR,
  erfasst_am         DATE,
  gueltig_ab         DATE,             -- halboffen: gueltig_ab <= Tag < gueltig_bis
  gueltig_bis        DATE,             -- offenes Ende 9999-12-31
  ist_aktuell        BOOLEAN
);

-- ---------------------------------------------------------------
-- 1  Platzhalter mit festem Key
--    Lücke 2: der zweite Platzhalter nach Beschluss 1.4
MERGE INTO mart.dim_kunde t
USING (SELECT -1 AS kunde_sid, 'UNBEKANNT' AS kunde_id, 'UNBEKANNT' AS segment
       UNION ALL
       SELECT /* Lücke 2 */) s
ON t.kunde_sid = s.kunde_sid
WHEN NOT MATCHED THEN INSERT (kunde_sid, kunde_id, segment, gueltig_ab, gueltig_bis, ist_aktuell)
  VALUES (s.kunde_sid, s.kunde_id, s.segment, '1900-01-01'::DATE, '9999-12-31'::DATE, TRUE);

-- ---------------------------------------------------------------
-- 2  Versionen aus allen Abzügen berechnen und per MERGE übernehmen
--    Lücke 3: Wann beginnt eine neue Version? Die erste gilt ab erfasst_am.
--    Lücke 4: Ende einer Version, halboffen; die letzte bleibt offen
--    Lücke 5: Key des MERGE. Woran erkennt ein zweiter Lauf eine
--             Version, die es schon gibt?
MERGE INTO mart.dim_kunde t
USING (
  WITH snapshots AS (
    SELECT k.*,
           LAG(segment) OVER (PARTITION BY kunde_id ORDER BY abzug_am)  AS previous_segment,
           ROW_NUMBER() OVER (PARTITION BY kunde_id ORDER BY abzug_am) AS snapshot_no
    FROM core.kunde_abzug k
  ), versions AS (
    SELECT kunde_id, segment, IFF(snapshot_no = 1, erfasst_am, abzug_am) AS gueltig_ab
    FROM snapshots
    WHERE /* Lücke 3 */
  ), latest AS (
    -- Type 1: Stand des letzten Abzugs; für ort der letzte bekannte Wert
    SELECT kunde_id, geschlecht, alter_jahre, region, land, akquisitionskanal, erfasst_am,
           LAST_VALUE(ort IGNORE NULLS) OVER (
             PARTITION BY kunde_id ORDER BY abzug_am
             ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING) AS ort
    FROM core.kunde_abzug
    QUALIFY ROW_NUMBER() OVER (PARTITION BY kunde_id ORDER BY abzug_am DESC) = 1
  )
  SELECT v.kunde_id, l.geschlecht, l.alter_jahre, l.ort, l.region, l.land,
         l.akquisitionskanal, v.segment, l.erfasst_am, v.gueltig_ab,
         /* Lücke 4 */                                                       AS gueltig_bis,
         LEAD(v.gueltig_ab) OVER (PARTITION BY v.kunde_id ORDER BY v.gueltig_ab) IS NULL AS ist_aktuell
  FROM versions v
  JOIN latest l ON l.kunde_id = v.kunde_id
) s
ON /* Lücke 5 */
WHEN MATCHED THEN UPDATE SET
  geschlecht = s.geschlecht, alter_jahre = s.alter_jahre, ort = s.ort, region = s.region,
  land = s.land, akquisitionskanal = s.akquisitionskanal, erfasst_am = s.erfasst_am,
  gueltig_bis = s.gueltig_bis, ist_aktuell = s.ist_aktuell
WHEN NOT MATCHED THEN INSERT
  (kunde_id, geschlecht, alter_jahre, ort, region, land, akquisitionskanal, segment,
   erfasst_am, gueltig_ab, gueltig_bis, ist_aktuell)
VALUES
  (s.kunde_id, s.geschlecht, s.alter_jahre, s.ort, s.region, s.land, s.akquisitionskanal,
   s.segment, s.erfasst_am, s.gueltig_ab, s.gueltig_bis, s.ist_aktuell);

-- ---------------------------------------------------------------
-- 3  Governance-Angaben, identisch mit dem Data Contract aus Aufgabe 1.5
COMMENT ON TABLE mart.dim_kunde IS $$
owner:            Team A
classification:   vertraulich
source_lineage:   core.kunde_abzug
contract_version: 1.0
freshness_slo:    verfügbar bis 07.00 des Folgetags nach einem Vollabzug
$$;

-- ---------------------------------------------------------------
-- 4  Kontrolle: Die Datei zweimal ausführen. Was darf sich zwischen den
--    beiden Läufen ändern, was nicht?
SELECT COUNT(*)                  AS row_count,
       COUNT_IF(ist_aktuell)     AS current_rows,
       COUNT_IF(kunde_sid < 0)   AS placeholders,
       MAX(kunde_sid)            AS highest_key
FROM mart.dim_kunde;

-- Aktuelle Sätze ohne bekannten Ort
SELECT COUNT(*) AS current_without_city
FROM mart.dim_kunde
WHERE ist_aktuell AND kunde_sid > 0 AND ort IS NULL;
