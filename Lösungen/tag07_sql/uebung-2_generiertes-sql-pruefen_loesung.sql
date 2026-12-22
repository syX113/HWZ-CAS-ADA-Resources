-- Lösung: Generiertes SQL prüfen
-- Zu zweit, 9 Minuten
-- Aufgabe: tag07_sql/uebung-2_generiertes-sql-pruefen.sql
-- Tipps und Erläuterungen: Lösungen/tag07_sql/uebung-2_generiertes-sql-pruefen.md

-- ---------------------------------------------------------------
-- Kurzfassung
-- Gemittelt wird über Positionen statt über Bestellungen, und jede Position
-- erscheint so oft, wie ihr Kunde Zeilen in CRM.RAW.KUNDE hat. Der Wert für
-- «privat» ist 68.70 statt 51.09.


-- ---------------------------------------------------------------
-- Die Query des Assistenten
-- erwartet: geschaeft 108.53, grosskunde 270.27, neu 60.30, privat 51.09
SELECT k.segment,
       ROUND(AVG(p.menge * CAST(REPLACE(p.einzelpreis, ',', '.') AS NUMBER(12,2))), 2) AS avg_order_value
FROM   SHOP.RAW.BESTELLUNG b
JOIN   SHOP.RAW.BESTELLPOSITION p ON p.bestell_id = b.bestell_id
JOIN   CRM.RAW.KUNDE k            ON k.kunde_id = b.kunde_id
WHERE  b.status <> 'storniert'
GROUP  BY k.segment
ORDER  BY k.segment;


-- ---------------------------------------------------------------
-- Schritt 2: Zeilen nach den Joins
-- erwartet: 183'783 Zeilen aus 48'125 Bestellungen; gemeint wären 71'633
-- Positionen aus 49'446 Bestellungen
SELECT COUNT(*)                     AS row_count,
       COUNT(DISTINCT b.bestell_id) AS order_count
FROM   SHOP.RAW.BESTELLUNG b
JOIN   SHOP.RAW.BESTELLPOSITION p ON p.bestell_id = b.bestell_id
JOIN   CRM.RAW.KUNDE k            ON k.kunde_id = b.kunde_id
WHERE  b.status <> 'storniert';


-- ---------------------------------------------------------------
-- Schritt 3: Fehler benennen
-- Kontrollwert zu Fehler 1: Zeilen je Kunde in CRM.RAW.KUNDE
-- erwartet: 262'878 Zeilen für 94'043 Kunden, also bis zu drei Abzüge und Dubletten
SELECT COUNT(*) AS row_count, COUNT(DISTINCT kunde_id) AS customer_count
FROM   CRM.RAW.KUNDE;

-- Kontrollwert zu Fehler 3 und 4: Bestellungen, die wegfallen
-- erwartet: 25 ohne Status, 1'495 ohne Stammsatz (davon 1'296 nicht storniert)
SELECT SUM(CASE WHEN b.status IS NULL THEN 1 ELSE 0 END) AS without_status,
       SUM(CASE WHEN k.kunde_id IS NULL THEN 1 ELSE 0 END) AS without_master,
       SUM(CASE WHEN k.kunde_id IS NULL
                 AND b.status IS DISTINCT FROM 'storniert' THEN 1 ELSE 0 END) AS without_master_not_cancelled
FROM   ARBEIT.CORE.BESTELLUNG b
LEFT JOIN ARBEIT.CORE.KUNDE k ON k.kunde_id = b.kunde_id;


-- ---------------------------------------------------------------
-- Schritt 4: Korrigierte Fassung
-- erwartet, je Segment Bestellungen und Bestellwert:
--   geschaeft        5'148   211.30
--   grosskunde          65   629.96
--   neu              6'079    85.80
--   ohne Stammsatz   1'296    90.15
--   privat          36'858    68.70
WITH order_value AS (
    SELECT b.bestell_id,
           b.kunde_id,
           SUM(p.umsatz) AS order_value
    FROM   ARBEIT.CORE.BESTELLUNG b
    JOIN   ARBEIT.CORE.BESTELLPOSITION p ON p.bestell_id = b.bestell_id
    WHERE  b.status IS DISTINCT FROM 'storniert'
    GROUP  BY b.bestell_id, b.kunde_id
)
SELECT COALESCE(k.segment, 'ohne Stammsatz') AS customer_segment,
       COUNT(*)                              AS order_count,
       ROUND(AVG(o.order_value), 2)          AS avg_order_value
FROM   order_value o
LEFT JOIN ARBEIT.CORE.KUNDE k ON k.kunde_id = o.kunde_id
GROUP  BY COALESCE(k.segment, 'ohne Stammsatz')
ORDER  BY customer_segment;

-- Gegenprobe: Umsatz geteilt durch Bestellungen, ohne AVG
-- erwartet: 4'299'423.38 geteilt durch 49'446 ergibt 86.95 über alle Segmente
SELECT SUM(p.umsatz)                                            AS revenue,
       COUNT(DISTINCT b.bestell_id)                             AS order_count,
       ROUND(SUM(p.umsatz) / COUNT(DISTINCT b.bestell_id), 2)   AS avg_order_value
FROM   ARBEIT.CORE.BESTELLUNG b
JOIN   ARBEIT.CORE.BESTELLPOSITION p ON p.bestell_id = b.bestell_id
WHERE  b.status IS DISTINCT FROM 'storniert';
