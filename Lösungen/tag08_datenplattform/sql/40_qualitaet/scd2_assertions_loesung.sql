-- Lösung: Review 2: vier Assertions je Type-2-Dimension, geprüft von einem anderen Team
-- Im Team, jedes Team prüft die Dimension eines anderen Teams
-- Aufgabe: tag08_datenplattform/sql/40_qualitaet/scd2_assertions.sql
-- Tipps und Erläuterungen: Lösungen/tag08_datenplattform/sql/40_qualitaet/scd2_assertions.md
--
-- Objekte           mart.dim_kunde (Team A), mart.dim_artikel (Team B)
-- Erwartet          jede Zeile 0. Jede andere Zahl ist ein Befund.
-- Kontext           beliebige Teamrolle; die Prüfung liest nur

USE DATABASE cas_ada;

WITH
-- 1  Surrogate Key eindeutig: Sonst verbindet eine Fact-Zeile zwei Versionen.
customer_duplicate_keys AS (
  SELECT COUNT(*) - COUNT(DISTINCT kunde_sid) AS findings FROM mart.dim_kunde
),
-- 2  genau ein aktueller Satz je Business Key: Sonst zählt «aktuell» doppelt.
--    SUM(IFF(...)) statt COUNT_IF: Ohne Treffer liefert COUNT_IF laut
--    Dokumentation NULL, und HAVING würde einen Key ohne aktuellen Satz übersehen.
customer_current AS (
  SELECT COUNT(*) AS findings
  FROM (SELECT kunde_id FROM mart.dim_kunde GROUP BY kunde_id HAVING SUM(IFF(ist_aktuell, 1, 0)) <> 1)
),
-- 3  keine Überschneidung: Sonst trifft ein Tag zwei Versionen (Fan-out).
customer_overlap AS (
  SELECT COUNT(*) AS findings
  FROM mart.dim_kunde a
  JOIN mart.dim_kunde b
    ON a.kunde_id = b.kunde_id AND a.kunde_sid < b.kunde_sid
   AND a.gueltig_ab < b.gueltig_bis AND b.gueltig_ab < a.gueltig_bis
),
-- 4  keine Lücke: Sonst findet ein Tag keine Version (Platzhalter -1).
customer_gap AS (
  SELECT COUNT(*) AS findings
  FROM (SELECT gueltig_bis,
               LEAD(gueltig_ab) OVER (PARTITION BY kunde_id ORDER BY gueltig_ab) AS next_start
        FROM mart.dim_kunde)
  WHERE next_start IS NOT NULL AND next_start <> gueltig_bis
),
-- Zusatz: kein leerer Zeitraum (gueltig_ab vor gueltig_bis)
customer_empty AS (
  SELECT COUNT(*) AS findings FROM mart.dim_kunde WHERE gueltig_ab >= gueltig_bis
),
article_duplicate_keys AS (
  SELECT COUNT(*) - COUNT(DISTINCT artikel_sid) AS findings FROM mart.dim_artikel
),
article_current AS (
  SELECT COUNT(*) AS findings
  FROM (SELECT artikel_id FROM mart.dim_artikel GROUP BY artikel_id HAVING SUM(IFF(ist_aktuell, 1, 0)) <> 1)
),
article_overlap AS (
  SELECT COUNT(*) AS findings
  FROM mart.dim_artikel a
  JOIN mart.dim_artikel b
    ON a.artikel_id = b.artikel_id AND a.artikel_sid < b.artikel_sid
   AND a.gueltig_ab < b.gueltig_bis AND b.gueltig_ab < a.gueltig_bis
),
article_gap AS (
  SELECT COUNT(*) AS findings
  FROM (SELECT gueltig_bis,
               LEAD(gueltig_ab) OVER (PARTITION BY artikel_id ORDER BY gueltig_ab) AS next_start
        FROM mart.dim_artikel)
  WHERE next_start IS NOT NULL AND next_start <> gueltig_bis
),
article_empty AS (
  SELECT COUNT(*) AS findings FROM mart.dim_artikel WHERE gueltig_ab >= gueltig_bis
)
SELECT 'dim_kunde' AS dimension, 'Surrogate Key eindeutig' AS assertion, findings FROM customer_duplicate_keys
UNION ALL SELECT 'dim_kunde', 'ein aktueller Satz je Business Key', findings FROM customer_current
UNION ALL SELECT 'dim_kunde', 'keine Überschneidung', findings FROM customer_overlap
UNION ALL SELECT 'dim_kunde', 'keine Lücke', findings FROM customer_gap
UNION ALL SELECT 'dim_kunde', 'kein leerer Zeitraum', findings FROM customer_empty
UNION ALL SELECT 'dim_artikel', 'Surrogate Key eindeutig', findings FROM article_duplicate_keys
UNION ALL SELECT 'dim_artikel', 'ein aktueller Satz je Business Key', findings FROM article_current
UNION ALL SELECT 'dim_artikel', 'keine Überschneidung', findings FROM article_overlap
UNION ALL SELECT 'dim_artikel', 'keine Lücke', findings FROM article_gap
UNION ALL SELECT 'dim_artikel', 'kein leerer Zeitraum', findings FROM article_empty;

-- ---------------------------------------------------------------
-- Teams C und D: zwei Beschlüsse aus Teil 1, die ebenfalls ein Gate verdienen.
-- Platzhalter vorhanden und Key-Format wie vereinbart (je 0)
SELECT (SELECT 2 - COUNT(*) FROM mart.dim_kunde   WHERE kunde_sid IN (-1, -2))  AS missing_customer_placeholders,
       (SELECT 1 - COUNT(*) FROM mart.dim_artikel WHERE artikel_sid = -1)      AS missing_article_placeholder,
       (SELECT COUNT(*) FROM mart.dim_kunde
         WHERE kunde_sid > 0 AND NOT RLIKE(kunde_id, 'K[0-9]{6}'))              AS customer_keys_off_format,
       (SELECT COUNT(*) FROM mart.dim_artikel
         WHERE artikel_sid > 0 AND NOT RLIKE(artikel_id, 'A[0-9]{5}'))          AS article_keys_off_format;

-- ---------------------------------------------------------------
-- Kommentar beider Dimensionen gegen den Data Contract aus Aufgabe 1.5: fünf
-- Angaben, dim_kunde vertraulich, dim_artikel intern. Zur Zeit von Review 2
-- tragen beide Version 1.0; dim_artikel wird in Sprint 3 zu 1.1 (ist_inferred).
SELECT table_name, comment
FROM information_schema.tables
WHERE table_schema = 'MART' AND table_name IN ('DIM_KUNDE', 'DIM_ARTIKEL');
