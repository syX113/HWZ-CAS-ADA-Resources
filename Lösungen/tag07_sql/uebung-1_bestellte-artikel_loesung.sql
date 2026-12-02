-- Lösung: Bestellte Artikel
-- Format: Zeilenbilanz und Fehlersuche | Richtzeit: 8 Minuten | Sozialform: einzeln, Abgleich zu zweit
-- Aufgabe: tag07_sql/uebung-1_bestellte-artikel.sql | Tipps und Begründung: Lösungen/tag07_sql/uebung-1_bestellte-artikel.md

-- ---------------------------------------------------------------
-- Kurzfassung
-- 159'446 entsteht durch Fan-out: anzahl_artikel steht einmal je Bestellung
-- und wird nach dem Join für jede Position der Bestellung wiederholt.


-- ---------------------------------------------------------------
-- Schritt 1 · Zeilenbilanz
-- erwartet: INNER 84'169 · LEFT, Bestellungen links 84'177 ·
--           LEFT, Positionen links 84'310 · FULL 84'318
SELECT 'INNER JOIN' AS join_type, COUNT(*) AS row_count
FROM   SHOP.RAW.BESTELLUNG b
JOIN   SHOP.RAW.BESTELLPOSITION p ON p.bestell_id = b.bestell_id
UNION ALL
SELECT 'LEFT JOIN, Bestellungen links', COUNT(*)
FROM   SHOP.RAW.BESTELLUNG b
LEFT JOIN SHOP.RAW.BESTELLPOSITION p ON p.bestell_id = b.bestell_id
UNION ALL
SELECT 'LEFT JOIN, Positionen links', COUNT(*)
FROM   SHOP.RAW.BESTELLPOSITION p
LEFT JOIN SHOP.RAW.BESTELLUNG b ON b.bestell_id = p.bestell_id
UNION ALL
SELECT 'FULL OUTER JOIN', COUNT(*)
FROM   SHOP.RAW.BESTELLUNG b
FULL OUTER JOIN SHOP.RAW.BESTELLPOSITION p ON p.bestell_id = b.bestell_id;


-- ---------------------------------------------------------------
-- Schritt 2 · Summe vor und nach dem Join
-- erwartet: 84'186 vor, 159'446 nach dem Join
SELECT (SELECT SUM(anzahl_artikel)
        FROM   SHOP.RAW.BESTELLUNG)                           AS sum_before_join,
       (SELECT SUM(b.anzahl_artikel)
        FROM   SHOP.RAW.BESTELLUNG b
        JOIN   SHOP.RAW.BESTELLPOSITION p ON p.bestell_id = b.bestell_id) AS sum_after_join;

-- Gegenprobe zum Fan-out: Jede Bestellung zählt anzahl_artikel so oft,
-- wie sie Positionen hat. Die Summe von anzahl_artikel mal Positionen
-- ergibt dieselbe Zahl. erwartet: 159'446
WITH line_count AS (
    SELECT bestell_id, COUNT(*) AS lines
    FROM   SHOP.RAW.BESTELLPOSITION
    GROUP  BY bestell_id
)
SELECT SUM(b.anzahl_artikel * l.lines) AS sum_times_lines
FROM   SHOP.RAW.BESTELLUNG b
JOIN   line_count l ON l.bestell_id = b.bestell_id;


-- ---------------------------------------------------------------
-- Schritt 3 · Positionen ohne Bestellung
-- erwartet: 124 aus bestellposition_2025-02-12.csv, 17 an anderen Tagen;
-- zusammen 141. Nach Ursache: 123 Positionen, deren Bestelldatei (12.2.)
-- leer ist, und 18 mit Nummern B99..., zu denen es keine Bestellung gibt.
SELECT CASE WHEN p.quelldatei = 'bestellposition_2025-02-12.csv'
            THEN '12.2.2025' ELSE 'andere Tage' END AS origin,
       COUNT(*) AS line_count
FROM   SHOP.RAW.BESTELLPOSITION p
WHERE  NOT EXISTS (SELECT 1
                   FROM   SHOP.RAW.BESTELLUNG b
                   WHERE  b.bestell_id = p.bestell_id)
GROUP  BY origin
ORDER  BY origin;


-- ---------------------------------------------------------------
-- Schritt 4 · Kandidaten für die Antwort
-- erwartet: 84'310 Positionen, Menge 84'304 (6 Positionen mit Menge 0);
-- mit gültiger Bestellung 84'169 Positionen und Menge 84'163;
-- ohne stornierte Bestellungen 71'633 Positionen und Menge 71'627
SELECT 'alle Positionen' AS scope, COUNT(*) AS line_count, SUM(p.menge) AS quantity
FROM   SHOP.RAW.BESTELLPOSITION p
UNION ALL
SELECT 'mit Bestellung', COUNT(*), SUM(p.menge)
FROM   SHOP.RAW.BESTELLPOSITION p
JOIN   SHOP.RAW.BESTELLUNG b ON b.bestell_id = p.bestell_id
UNION ALL
SELECT 'mit Bestellung, nicht storniert', COUNT(*), SUM(p.menge)
FROM   SHOP.RAW.BESTELLPOSITION p
JOIN   SHOP.RAW.BESTELLUNG b ON b.bestell_id = p.bestell_id
WHERE  b.status IS DISTINCT FROM 'storniert';
