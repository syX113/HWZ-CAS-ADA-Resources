-- Lösung: Die Fact Table laden
-- Zuerst allein, dann zu zweit, 20 Minuten
-- Aufgabe: tag07_sql/uebung-4_fact-table-laden.sql
-- Tipps und Erläuterungen: Lösungen/tag07_sql/uebung-4_fact-table-laden.md

-- ---------------------------------------------------------------
-- Kurzfassung
-- 71'633 Zeilen, 4'299'423.38 CHF, 1'902 Zeilen mit kunde_sid = -1, keine
-- mit artikel_sid = -1. Bilanz: 5'049'041.41 - 740'262.21 - 9'355.82
-- = 4'299'423.38, unerklärt 0.00.


-- ---------------------------------------------------------------
-- Schritt 2: Lade-Query
-- Eine Zeile je Position einer nicht stornierten Bestellung.
CREATE OR REPLACE TABLE ARBEIT.MART.FAKT_BESTELLUNG AS
SELECT d.datum_sid,
       COALESCE(k.kunde_sid, -1)    AS kunde_sid,       -- Lücke 3
       COALESCE(a.artikel_sid, -1)  AS artikel_sid,
       b.bestell_id,                                     -- Degenerate Dimension
       p.position_nr,
       b.kanal,
       p.menge,                                          -- additiv
       p.umsatz                                          -- additiv
FROM   ARBEIT.CORE.BESTELLPOSITION p
JOIN   ARBEIT.CORE.BESTELLUNG b  ON b.bestell_id = p.bestell_id
JOIN   ARBEIT.MART.DIM_DATUM d   ON d.datum = b.bestelltag
LEFT JOIN ARBEIT.MART.DIM_KUNDE k
       ON k.kunde_id = b.kunde_id
      AND b.bestelltag >= k.gueltig_ab                   -- Lücke 1
      AND b.bestelltag <  k.gueltig_bis
LEFT JOIN ARBEIT.MART.DIM_ARTIKEL a
       ON a.artikel_id = p.artikel_id
      AND b.bestelltag >= a.gueltig_ab                   -- Lücke 2
      AND b.bestelltag <  a.gueltig_bis
WHERE  b.status IS DISTINCT FROM 'storniert';            -- Lücke 4


-- ---------------------------------------------------------------
-- Schritt 3: Kontrollwerte
-- erwartet: 71'633 Zeilen, 4'299'423.38 Umsatz, 49'446 Bestellungen,
-- 1'902 Zeilen mit kunde_sid = -1, 0 mit artikel_sid = -1
SELECT COUNT(*)                                           AS row_count,
       SUM(umsatz)                                        AS revenue,
       COUNT(DISTINCT bestell_id)                         AS order_count,
       SUM(CASE WHEN kunde_sid = -1 THEN 1 ELSE 0 END)    AS unknown_customer_rows,
       SUM(CASE WHEN artikel_sid = -1 THEN 1 ELSE 0 END)  AS unknown_article_rows
FROM   ARBEIT.MART.FAKT_BESTELLUNG;

-- Herkunft der Zeilen mit kunde_sid = -1
-- erwartet: 1'865 ab 15.11.2025, fast alle von Kunden, die nach dem letzten
-- Abzug erfasst wurden; 37 vor 15.11.2025 mit Kundennummern ausserhalb des
-- Nummernkreises K000001 bis K100000
SELECT CASE WHEN b.bestelltag >= DATE '2025-11-15' THEN 'ab 15.11.2025'
            ELSE 'vor 15.11.2025' END AS period,
       COUNT(*)                       AS row_count
FROM   ARBEIT.MART.FAKT_BESTELLUNG f
JOIN   ARBEIT.CORE.BESTELLUNG b ON b.bestell_id = f.bestell_id
WHERE  f.kunde_sid = -1
GROUP  BY period
ORDER  BY period;


-- ---------------------------------------------------------------
-- Schritt 4: Bilanz
-- erwartet: Quelle 5'049'041.41, storniert 740'262.21, ohne Bestellung
-- 9'355.82, Ziel 4'299'423.38, unerklärt 0.00
WITH source AS (
    SELECT SUM(umsatz) AS amount
    FROM   ARBEIT.CORE.BESTELLPOSITION
),
excluded_cancelled AS (
    SELECT SUM(p.umsatz) AS amount
    FROM   ARBEIT.CORE.BESTELLPOSITION p
    JOIN   ARBEIT.CORE.BESTELLUNG b ON b.bestell_id = p.bestell_id
    WHERE  b.status = 'storniert'
),
excluded_without_order AS (
    SELECT SUM(p.umsatz) AS amount
    FROM   ARBEIT.CORE.BESTELLPOSITION p
    WHERE  NOT EXISTS (SELECT 1 FROM ARBEIT.CORE.BESTELLUNG b
                       WHERE  b.bestell_id = p.bestell_id)
),
target AS (
    SELECT SUM(umsatz) AS amount
    FROM   ARBEIT.MART.FAKT_BESTELLUNG
)
SELECT s.amount                                    AS source_amount,
       c.amount                                    AS cancelled_amount,
       w.amount                                    AS without_order_amount,
       t.amount                                    AS target_amount,
       s.amount - c.amount - w.amount - t.amount   AS unexplained_difference
FROM   source s
CROSS JOIN excluded_cancelled c
CROSS JOIN excluded_without_order w
CROSS JOIN target t;

-- Gegenprobe auf zweitem Weg: Umsatz je Monat aus der Fact Table gegen den
-- Core Layer, in beide Richtungen verglichen
-- erwartet: 0 und 0
WITH fact_month AS (
    SELECT d.monat AS order_month, SUM(f.umsatz) AS revenue
    FROM   ARBEIT.MART.FAKT_BESTELLUNG f
    JOIN   ARBEIT.MART.DIM_DATUM d ON d.datum_sid = f.datum_sid
    GROUP  BY d.monat
),
core_month AS (
    SELECT MONTH(b.bestelltag) AS order_month, SUM(p.umsatz) AS revenue
    FROM   ARBEIT.CORE.BESTELLPOSITION p
    JOIN   ARBEIT.CORE.BESTELLUNG b ON b.bestell_id = p.bestell_id
    WHERE  b.status IS DISTINCT FROM 'storniert'
    GROUP  BY MONTH(b.bestelltag)
)
SELECT (SELECT COUNT(*) FROM (SELECT * FROM fact_month EXCEPT SELECT * FROM core_month)) AS only_in_fact,
       (SELECT COUNT(*) FROM (SELECT * FROM core_month EXCEPT SELECT * FROM fact_month)) AS only_in_core;
