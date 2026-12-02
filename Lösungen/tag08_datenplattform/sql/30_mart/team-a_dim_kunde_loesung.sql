-- Lösung: Team A, Sprint 2b: dim_kunde, Slowly Changing Dimension Type 2 auf segment
-- Format: Lücke im Gerüst | Richtzeit: 30 Minuten | Sozialform: im Team
-- Aufgabe: tag08_datenplattform/sql/30_mart/team-a_dim_kunde.sql | Tipps und Begründung: Lösungen/tag08_datenplattform/sql/30_mart/team-a_dim_kunde.md
--
-- Objekt            mart.dim_kunde
-- Grain             eine Zeile je Kunde und Gültigkeitszeitraum
-- Keys              kunde_sid aus mart.seq_kunde, Business Key kunde_id
-- Historisierung    Type 2: segment. Type 1: übrige Attribute, letzter
--                   bekannter Wert; ein fehlender Ort ist kein Umzug.
-- Platzhalter       -1 UNBEKANNT (Kundennummer ohne Stammsatz),
--                   -2 NICHT_ANGEMELDET (Event ohne kunde_id)
-- Kontrollwert      116'684 Sätze, davon 94'045 aktuell (je mit 2 Platzhaltern);
--                   22'639 Segmentwechsel
-- Kontext           Rolle TEAM_A, Warehouse WH_TEAM_A
-- Ladelauf          MERGE: bestehende Sätze behalten ihren Surrogate Key,
--                   neue Versionen kommen hinzu, alte werden abgeschlossen.
--                   name und email bleiben in CORE: Keine Auswertung braucht sie.

USE DATABASE cas_ada;

CREATE SEQUENCE IF NOT EXISTS mart.seq_kunde START WITH 1 INCREMENT BY 1;

CREATE TABLE IF NOT EXISTS mart.dim_kunde (
  kunde_sid          NUMBER DEFAULT mart.seq_kunde.NEXTVAL,  -- Surrogate Key
  kunde_id           VARCHAR,          -- Business Key
  geschlecht         VARCHAR,          -- Type 1
  alter_jahre        NUMBER,           -- Type 1
  ort                VARCHAR,          -- Type 1, letzter bekannter Wert
  region             VARCHAR,          -- Type 1
  land               VARCHAR,          -- Type 1
  akquisitionskanal  VARCHAR,          -- Type 1
  segment            VARCHAR,          -- Type 2
  erfasst_am         DATE,             -- Type 1
  gueltig_ab         DATE,             -- halboffen: gueltig_ab <= Tag < gueltig_bis
  gueltig_bis        DATE,             -- offenes Ende 9999-12-31
  ist_aktuell        BOOLEAN
);

-- ---------------------------------------------------------------
-- 1  Platzhalter mit festem Key, gültig über jeden denkbaren Zeitraum
MERGE INTO mart.dim_kunde t
USING (SELECT -1 AS kunde_sid, 'UNBEKANNT' AS kunde_id, 'UNBEKANNT' AS segment
       UNION ALL
       SELECT -2, 'NICHT_ANGEMELDET', 'NICHT_ANGEMELDET') s
ON t.kunde_sid = s.kunde_sid
WHEN NOT MATCHED THEN INSERT (kunde_sid, kunde_id, segment, gueltig_ab, gueltig_bis, ist_aktuell)
  VALUES (s.kunde_sid, s.kunde_id, s.segment, '1900-01-01'::DATE, '9999-12-31'::DATE, TRUE);

-- ---------------------------------------------------------------
-- 2  Versionen aus allen Abzügen berechnen und per MERGE übernehmen.
--    Key des MERGE: kunde_id und gueltig_ab. Eine Version, die es schon
--    gibt, wird nachgeführt (Type-1-Werte, Ende des Zeitraums); eine neue
--    Version erhält über den DEFAULT den nächsten Wert der Sequenz.
MERGE INTO mart.dim_kunde t
USING (
  WITH snapshots AS (
    SELECT k.*,
           LAG(segment) OVER (PARTITION BY kunde_id ORDER BY abzug_am)  AS previous_segment,
           ROW_NUMBER() OVER (PARTITION BY kunde_id ORDER BY abzug_am) AS snapshot_no
    FROM core.kunde_abzug k
  ), versions AS (
    -- neue Version nur bei geändertem segment; die erste gilt ab erfasst_am
    SELECT kunde_id, segment, IFF(snapshot_no = 1, erfasst_am, abzug_am) AS gueltig_ab
    FROM snapshots
    WHERE snapshot_no = 1 OR segment <> previous_segment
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
         COALESCE(LEAD(v.gueltig_ab) OVER (PARTITION BY v.kunde_id ORDER BY v.gueltig_ab),
                  '9999-12-31'::DATE)                                               AS gueltig_bis,
         LEAD(v.gueltig_ab) OVER (PARTITION BY v.kunde_id ORDER BY v.gueltig_ab) IS NULL AS ist_aktuell
  FROM versions v
  JOIN latest l ON l.kunde_id = v.kunde_id
) s
ON t.kunde_id = s.kunde_id AND t.gueltig_ab = s.gueltig_ab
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
-- 3  Governance-Angaben, identisch mit dem Data Contract (vertraege/dim_kunde.yml)
COMMENT ON TABLE mart.dim_kunde IS $$
owner:            Team A
classification:   vertraulich
source_lineage:   core.kunde_abzug
contract_version: 1.0
freshness_slo:    verfügbar bis 07.00 des Folgetags nach einem Vollabzug
$$;

-- ---------------------------------------------------------------
-- 4  Kontrolle: 116'684 / 94'045 / 2. Ein zweiter Lauf ändert keine Zahl.
SELECT COUNT(*)                  AS row_count,
       COUNT_IF(ist_aktuell)     AS current_rows,
       COUNT_IF(kunde_sid < 0)   AS placeholders,
       MAX(kunde_sid)            AS highest_key      -- bleibt beim zweiten Lauf gleich
FROM mart.dim_kunde;

-- Aktuelle Sätze ohne bekannten Ort (902): Type 1 kann nur zeigen, was je geliefert wurde
SELECT COUNT(*) AS current_without_city
FROM mart.dim_kunde
WHERE ist_aktuell AND kunde_sid > 0 AND ort IS NULL;
-- Die vier Assertions stehen in sql/40_qualitaet/scd2_assertions.sql.
