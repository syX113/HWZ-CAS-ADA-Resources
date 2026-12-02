-- Lösung: Ein abgeschlossenes Quartal
-- Format: Erklärung in drei Sätzen, Abwägung mit Kipppunkt | Richtzeit: 15 Minuten, danach 10 Minuten Plenum | Sozialform: zu zweit
-- Aufgabe: tag07_sql/uebung-5_abgeschlossenes-quartal.sql | Tipps und Begründung: Lösungen/tag07_sql/uebung-5_abgeschlossenes-quartal.md

-- ---------------------------------------------------------------
-- Kurzfassung
-- Die View verteilt dieselben 739'204.39 CHF bei jedem Abruf nach dem
-- neuesten Abzug. Für die Prämien gilt das Segment am Bestelltag, festgehalten
-- beim Abschluss. Auch DIM_KUNDE ändert diese Zahl noch, wenn Kunden erst
-- spät in einen Abzug kommen.


-- ---------------------------------------------------------------
-- Schritt 1a · Die Summe bleibt · erwartet 12'393 Positionen, 739'204.39
SELECT COUNT(*) AS line_count, SUM(p.umsatz) AS revenue
FROM   ARBEIT.CORE.BESTELLPOSITION p
JOIN   ARBEIT.CORE.BESTELLUNG b ON b.bestell_id = p.bestell_id
WHERE  b.status IS DISTINCT FROM 'storniert'
  AND  b.bestelltag < DATE '2025-04-01';


-- ---------------------------------------------------------------
-- Schritt 1b · Wohin «neu» wandert
-- Kunden, die am 15.3. als «neu» geführt sind, nach ihrem Segment am 15.7.
-- erwartet 1'565 Kunden mit 137'086.06: privat 1'433 mit 99'992.67,
-- geschaeft 130 mit 36'884.44, grosskunde 1 mit 208.95, neu 1 mit 0.00
-- Grain von q1_lines: eine Zeile je Position einer nicht stornierten
-- Bestellung im ersten Quartal.
WITH q1_lines AS (
    SELECT b.kunde_id, p.umsatz
    FROM   ARBEIT.CORE.BESTELLPOSITION p
    JOIN   ARBEIT.CORE.BESTELLUNG b ON b.bestell_id = p.bestell_id
    WHERE  b.status IS DISTINCT FROM 'storniert'
      AND  b.bestelltag < DATE '2025-04-01'
)
SELECT s7.segment                 AS segment_on_0715,
       COUNT(DISTINCT l.kunde_id) AS customer_count,
       SUM(l.umsatz)              AS revenue
FROM   q1_lines l
JOIN   ARBEIT.CORE.KUNDE_ABZUG s3
       ON s3.kunde_id = l.kunde_id AND s3.abzug_am = DATE '2025-03-15'
JOIN   ARBEIT.CORE.KUNDE_ABZUG s7
       ON s7.kunde_id = l.kunde_id AND s7.abzug_am = DATE '2025-07-15'
WHERE  s3.segment = 'neu'
GROUP BY s7.segment
ORDER BY revenue DESC;


-- ---------------------------------------------------------------
-- Schritt 1c · Warum auch Type 2 sich bewegt
-- Kunden mit Kauf im ersten Quartal, die erst im Abzug vom 15.7. stehen
-- erwartet 24 Kunden, 36 Positionen, 1'593.77, erfasst vom 15.3. bis 28.3.,
-- bestellt vom 19.3. bis 31.3.
-- Grain von late_lines: eine Zeile je Position eines spät erfassten Kunden.
WITH late_lines AS (
    SELECT b.kunde_id, b.bestelltag, p.umsatz, s7.erfasst_am
    FROM   ARBEIT.CORE.BESTELLPOSITION p
    JOIN   ARBEIT.CORE.BESTELLUNG b ON b.bestell_id = p.bestell_id
    JOIN   ARBEIT.CORE.KUNDE_ABZUG s7
           ON s7.kunde_id = b.kunde_id AND s7.abzug_am = DATE '2025-07-15'
    WHERE  b.status IS DISTINCT FROM 'storniert'
      AND  b.bestelltag < DATE '2025-04-01'
      AND  NOT EXISTS (SELECT 1 FROM ARBEIT.CORE.KUNDE_ABZUG s3
                       WHERE  s3.kunde_id = b.kunde_id
                         AND  s3.abzug_am = DATE '2025-03-15')
)
SELECT COUNT(DISTINCT kunde_id) AS customer_count,
       COUNT(*)                 AS line_count,
       SUM(umsatz)              AS revenue,
       MIN(erfasst_am)          AS first_recorded,
       MAX(erfasst_am)          AS last_recorded,
       MIN(bestelltag)          AS first_order,
       MAX(bestelltag)          AS last_order
FROM   late_lines;


-- ---------------------------------------------------------------
-- Schritt 2 · Dasselbe Quartal, viermal gelesen
-- erwartet je Segment April, August, Dezember, am Bestelltag:
--   UNBEKANNT     1'910.77      317.00      317.00      317.00
--   geschaeft   132'791.05  197'812.28  221'187.79  132'791.05
--   grosskunde    5'311.04    6'795.32    7'196.68    5'311.04
--   neu         137'086.06        0.00        0.00  137'086.06
--   privat      462'105.47  534'279.79  510'502.92  463'699.24
-- Am Bestelltag gleich wie im April, ausser den 1'593.77 aus Schritt 1c:
-- im April «UNBEKANNT», heute «privat».
-- Grain von q1_lines: eine Zeile je Position einer nicht stornierten
-- Bestellung im ersten Quartal.
WITH q1_lines AS (
    SELECT b.kunde_id, b.bestelltag, p.umsatz
    FROM   ARBEIT.CORE.BESTELLPOSITION p
    JOIN   ARBEIT.CORE.BESTELLUNG b ON b.bestell_id = p.bestell_id
    WHERE  b.status IS DISTINCT FROM 'storniert'
      AND  b.bestelltag < DATE '2025-04-01'
),
-- Grain von readings: eine Zeile je Position und Lesart.
readings AS (
    SELECT CASE a.abzug_am WHEN DATE '2025-03-15' THEN 'april'
                           WHEN DATE '2025-07-15' THEN 'august'
                           ELSE 'december' END   AS reading,
           COALESCE(k.segment, 'UNBEKANNT')      AS segment,
           l.umsatz
    FROM   q1_lines l
    CROSS JOIN (SELECT DISTINCT abzug_am FROM ARBEIT.CORE.KUNDE_ABZUG) a
    LEFT JOIN ARBEIT.CORE.KUNDE_ABZUG k
           ON k.kunde_id = l.kunde_id AND k.abzug_am = a.abzug_am
    UNION ALL
    SELECT 'order_day', COALESCE(d.segment, 'UNBEKANNT'), l.umsatz
    FROM   q1_lines l
    LEFT JOIN ARBEIT.MART.DIM_KUNDE d
           ON d.kunde_id = l.kunde_id
          AND l.bestelltag >= d.gueltig_ab
          AND l.bestelltag <  d.gueltig_bis
)
SELECT segment,
       SUM(CASE WHEN reading = 'april'     THEN umsatz ELSE 0 END) AS view_in_april,
       SUM(CASE WHEN reading = 'august'    THEN umsatz ELSE 0 END) AS view_in_august,
       SUM(CASE WHEN reading = 'december'  THEN umsatz ELSE 0 END) AS view_in_december,
       SUM(CASE WHEN reading = 'order_day' THEN umsatz ELSE 0 END) AS segment_on_order_day
FROM   readings
GROUP BY segment
ORDER BY segment;


-- ---------------------------------------------------------------
-- Ergänzung · Die 317.00 bei «UNBEKANNT» ab August
-- Positionen von Kunden, die in keinem Abzug stehen · erwartet 2 Kunden,
-- 2 Positionen, 317.00
SELECT COUNT(DISTINCT b.kunde_id) AS customer_count,
       COUNT(*)                   AS line_count,
       SUM(p.umsatz)              AS revenue
FROM   ARBEIT.CORE.BESTELLPOSITION p
JOIN   ARBEIT.CORE.BESTELLUNG b ON b.bestell_id = p.bestell_id
WHERE  b.status IS DISTINCT FROM 'storniert'
  AND  b.bestelltag < DATE '2025-04-01'
  AND  NOT EXISTS (SELECT 1 FROM ARBEIT.CORE.KUNDE_ABZUG k
                   WHERE  k.kunde_id = b.kunde_id);
