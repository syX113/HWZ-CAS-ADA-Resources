-- Lösung: Team A, Sprint 3: fakt_bestellung
-- Format: Lücke im Gerüst | Richtzeit: 40 Minuten | Sozialform: im Team
-- Aufgabe: tag08_datenplattform/sql/30_mart/team-a_fakt_bestellung.sql | Tipps und Begründung: Lösungen/tag08_datenplattform/sql/30_mart/team-a_fakt_bestellung.md
--
-- Objekt            mart.fakt_bestellung
-- Grain             eine Zeile je Position einer nicht stornierten Bestellung
--                   (wie an Tag 7); bestell_id und position_nr als Degenerate
--                   Dimension. Dimensionen: Tag, Kunde, Artikel, Kanal.
-- Kennzahlen        menge, umsatz: additiv über alle Dimensionen
-- Ladeschnitt       1.1.2026, 00.00 Uhr Europe/Zurich, auf bestelltag
-- Kontrollwert      71'633 Zeilen, umsatz 4'299'423.38, menge 71'627;
--                   1'902 Zeilen mit kunde_sid -1 (116'831.80 CHF)
-- Kontext           Rolle TEAM_A, Warehouse WH_TEAM_A
-- Ladelauf          Full Load: Die Batch-Quellen liefern vollständig, jeder Lauf
--                   berechnet die Tabelle neu. Wiederholen ändert nichts.

USE DATABASE cas_ada;

CREATE OR REPLACE TABLE mart.fakt_bestellung AS
SELECT d.datum_sid,
       COALESCE(k.kunde_sid, -1)    AS kunde_sid,      -- Kundennummer ohne Stammsatz
       COALESCE(a.artikel_sid, -1)  AS artikel_sid,
       COALESCE(c.kanal_sid, -1)    AS kanal_sid,
       p.bestell_id,                                    -- Degenerate Dimension
       p.position_nr,
       p.menge,
       p.umsatz
FROM core.bestellposition p
JOIN core.bestellung b        ON b.bestell_id = p.bestell_id
JOIN mart.dim_datum d         ON d.datum = b.bestelltag
-- Version, die am Bestelltag galt: halboffener Zeitraum
LEFT JOIN mart.dim_kunde k    ON k.kunde_id = b.kunde_id
                             AND b.bestelltag >= k.gueltig_ab AND b.bestelltag < k.gueltig_bis
LEFT JOIN mart.dim_artikel a  ON a.artikel_id = p.artikel_id
                             AND b.bestelltag >= a.gueltig_ab AND b.bestelltag < a.gueltig_bis
LEFT JOIN mart.dim_kanal c    ON c.kanal_id = b.kanal
WHERE p.ist_gueltig
  AND b.bestelltag < '2026-01-01'::DATE;

-- Governance: Die Fact Table erbt von allen Beiträgen. dim_kunde ist
-- vertraulich, also ist es auch die Fact Table. Freshness: die trägste Quelle.
COMMENT ON TABLE mart.fakt_bestellung IS $$
owner:            Team A
classification:   vertraulich
source_lineage:   core.bestellposition, core.bestellung, mart.dim_datum, mart.dim_kunde,
                  mart.dim_artikel, mart.dim_kanal
contract_version: 1.0 (gegen dim_kunde 1.0, dim_artikel 1.1, dim_kanal 1.0, dim_datum 1.0)
freshness_slo:    verfügbar bis 07.00 des Folgetags
$$;

-- ---------------------------------------------------------------
-- 1  Grain belegen: Snowflake erzwingt keinen Primary Key (0)
SELECT COUNT(*) - COUNT(DISTINCT bestell_id, position_nr) AS duplicate_grain
FROM mart.fakt_bestellung;

-- ---------------------------------------------------------------
-- 2  Vollständigkeit gegen CORE: 71'633 und 4'299'423.38 auf beiden Seiten
SELECT (SELECT COUNT(*)    FROM core.bestellposition WHERE ist_gueltig) AS core_rows,
       (SELECT SUM(umsatz) FROM core.bestellposition WHERE ist_gueltig) AS core_revenue,
       (SELECT COUNT(*)    FROM mart.fakt_bestellung)                  AS fact_rows,
       (SELECT SUM(umsatz) FROM mart.fakt_bestellung)                  AS fact_revenue;

-- ---------------------------------------------------------------
-- 3  Platzhalter statt Entfernung: 1'902 Zeilen, 116'831.80 CHF; keine
--    Zeile mit artikel_sid -1 oder kanal_sid -1
SELECT COUNT_IF(kunde_sid = -1)               AS unknown_customer_rows,
       SUM(IFF(kunde_sid = -1, umsatz, 0))    AS unknown_customer_revenue,
       COUNT_IF(artikel_sid = -1)             AS unknown_article_rows,
       COUNT_IF(kanal_sid = -1)               AS unknown_channel_rows
FROM mart.fakt_bestellung;

-- ---------------------------------------------------------------
-- 4  Falle 1, Fan-out: ohne Zeitraumbedingung trifft jede Position jede
--    Preisversion ihres Artikels. 121'521 Zeilen und 7'348'742.74 CHF.
--    Die Grain-Prüfung hätte 49'888 überzählige Zeilen gemeldet; 39'342
--    Positionen stehen zwei- oder dreimal da. Mit der Position als Grain
--    fällt ein Fan-out schon bei Frage 2 von Review 3 auf.
SELECT COUNT(*)                                       AS row_count,
       COUNT(*) - COUNT(DISTINCT p.bestell_id, p.position_nr) AS duplicate_grain,
       SUM(p.umsatz)                                  AS revenue
FROM core.bestellposition p
JOIN core.bestellung b       ON b.bestell_id = p.bestell_id
JOIN mart.dim_artikel a      ON a.artikel_id = p.artikel_id
WHERE p.ist_gueltig;

-- ---------------------------------------------------------------
-- 5  Der Grain der Vorlage (Tag, Kunde, Artikel, Kanal) ergäbe 71'632 Zeilen:
--    Eine Kombination kommt in zwei Positionen vor. Die Summe bleibt gleich.
SELECT COUNT(*) AS rows_on_coarser_grain
FROM (SELECT DISTINCT datum_sid, kunde_sid, artikel_sid, kanal_sid FROM mart.fakt_bestellung);
