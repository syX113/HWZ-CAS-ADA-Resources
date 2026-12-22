-- Lösung: Retourenquote je Monat
-- In Gruppen zu dritt, 15 Minuten, danach 10 Minuten im Plenum
-- Aufgabe: tag07_sql/uebung-3_retourenquote.sql
-- Tipps und Erläuterungen: Lösungen/tag07_sql/uebung-3_retourenquote.md

-- ---------------------------------------------------------------
-- Kurzfassung
-- Eine Zeile in RETOURE.RAW.RETOURE ist eine Retoure, und jede Retoure
-- betrifft höchstens eine Position, gegeben durch Bestellung und Artikel.
-- Welches Datum den Monat bestimmt, hängt von der Frage ab. Die Quote
-- entsteht in der Query als Verhältnis zweier Summen.


-- ---------------------------------------------------------------
-- Schritt 1: Grain
-- erwartet: 8'581 Zeilen, 8'581 retoure_id, 8'581 Paare, Menge 8'580,
-- 3.1.2025 bis 10.1.2026. Eine Retoure hat Menge 0 und Wert 0.00.
SELECT COUNT(*)                                         AS row_count,
       COUNT(DISTINCT retoure_id)                       AS return_ids,
       COUNT(DISTINCT bestell_id || '|' || artikel_id)  AS order_article_pairs,
       SUM(menge)                                       AS quantity,
       MIN(retourdatum)                                 AS first_return,
       MAX(retourdatum)                                 AS last_return
FROM   RETOURE.RAW.RETOURE;

-- Ladeschnitt
-- erwartet: nach dem 31.12.2025 224 Retouren mit 14'402.72, bis dahin 8'357
-- mit 509'254.25
SELECT CASE WHEN retourdatum < DATE '2026-01-01' THEN 'bis 31.12.2025' ELSE 'ab 1.1.2026' END AS period,
       COUNT(*)        AS return_count,
       SUM(retourwert) AS returned
FROM   RETOURE.RAW.RETOURE
GROUP BY 1
ORDER BY 1 DESC;


-- ---------------------------------------------------------------
-- Schritt 2: Quote je Monat auf zwei Arten
-- erwartet: Januar 9.58 gegen 11.57, April 13.56 gegen 12.21,
-- Dezember 11.12 gegen 8.80; in den übrigen Monaten höchstens 0.65 Punkte
-- Unterschied.
-- Die CTE revenue hat eine Zeile je Monat mit dem Umsatz nicht stornierter
-- Bestellungen nach Bestellmonat.
WITH revenue AS (
    SELECT MONTH(b.bestelltag) AS month_nr, SUM(p.umsatz) AS revenue
    FROM   ARBEIT.CORE.BESTELLPOSITION p
    JOIN   ARBEIT.CORE.BESTELLUNG b ON b.bestell_id = p.bestell_id
    WHERE  b.status IS DISTINCT FROM 'storniert'
    GROUP BY MONTH(b.bestelltag)
),
-- by_return_month: eine Zeile je Monat mit dem Retourenwert nach Eingangsmonat
by_return_month AS (
    SELECT MONTH(retourdatum) AS month_nr, SUM(retourwert) AS returned
    FROM   RETOURE.RAW.RETOURE
    WHERE  retourdatum < DATE '2026-01-01'
    GROUP BY MONTH(retourdatum)
),
-- by_order_month: eine Zeile je Monat mit dem Retourenwert nach Bestellmonat
by_order_month AS (
    SELECT MONTH(b.bestelltag) AS month_nr, SUM(r.retourwert) AS returned
    FROM   RETOURE.RAW.RETOURE r
    JOIN   ARBEIT.CORE.BESTELLUNG b ON b.bestell_id = r.bestell_id
    WHERE  r.retourdatum < DATE '2026-01-01'
    GROUP BY MONTH(b.bestelltag)
)
SELECT v.month_nr,
       v.revenue,
       ROUND(100 * rm.returned / v.revenue, 2) AS pct_by_return_month,
       ROUND(100 * om.returned / v.revenue, 2) AS pct_by_order_month
FROM   revenue v
LEFT JOIN by_return_month rm ON rm.month_nr = v.month_nr
LEFT JOIN by_order_month  om ON om.month_nr = v.month_nr
ORDER BY v.month_nr;

-- Warum die Ränder abweichen: Retouren, die den Monat wechseln
-- erwartet: März zu April 121 Retouren mit 7'722.17, April zu Mai 85 mit
-- 4'585.00, Dezember zu Januar 2026 222 mit 14'292.85
SELECT MONTH(b.bestelltag)  AS order_month,
       YEAR(r.retourdatum)  AS return_year,
       MONTH(r.retourdatum) AS return_month,
       COUNT(*)             AS return_count,
       SUM(r.retourwert)    AS returned
FROM   RETOURE.RAW.RETOURE r
JOIN   ARBEIT.CORE.BESTELLUNG b ON b.bestell_id = r.bestell_id
WHERE  MONTH(r.retourdatum) <> MONTH(b.bestelltag)
  AND  MONTH(b.bestelltag) IN (3, 4, 12)
GROUP BY 1, 2, 3
ORDER BY 1, 2, 3;

-- Jahresquote
-- erwartet: 11.84 nach Eingangsdatum, 11.71 nach Bestelldatum
-- Nach Bestelldatum fehlen die 51 Retouren ohne gültige Bestellung (5'726.53).
SELECT ROUND(100 * (SELECT SUM(retourwert) FROM RETOURE.RAW.RETOURE
                    WHERE retourdatum < DATE '2026-01-01')
             / (SELECT SUM(p.umsatz)
                FROM   ARBEIT.CORE.BESTELLPOSITION p
                JOIN   ARBEIT.CORE.BESTELLUNG b ON b.bestell_id = p.bestell_id
                WHERE  b.status IS DISTINCT FROM 'storniert'), 2) AS pct_by_return_date,
       ROUND(100 * (SELECT SUM(r.retourwert) FROM RETOURE.RAW.RETOURE r
                    JOIN   ARBEIT.CORE.BESTELLUNG b ON b.bestell_id = r.bestell_id
                    WHERE  r.retourdatum < DATE '2026-01-01')
             / (SELECT SUM(p.umsatz)
                FROM   ARBEIT.CORE.BESTELLPOSITION p
                JOIN   ARBEIT.CORE.BESTELLUNG b ON b.bestell_id = p.bestell_id
                WHERE  b.status IS DISTINCT FROM 'storniert'), 2) AS pct_by_order_date;

-- Retouren ohne gültige Bestellung
-- erwartet: 51 mit 5'726.53 bis zum Ladeschnitt
SELECT COUNT(*) AS return_count, SUM(retourwert) AS returned
FROM   RETOURE.RAW.RETOURE r
WHERE  r.retourdatum < DATE '2026-01-01'
  AND  NOT EXISTS (SELECT 1 FROM ARBEIT.CORE.BESTELLUNG b WHERE b.bestell_id = r.bestell_id);


-- ---------------------------------------------------------------
-- Zum Vergleich: Retouren nur über bestell_id (Fan-out)
-- Retouren nur über bestell_id an die Positionen
-- erwartet: 15'879 Zeilen mit 967'185.50 statt 8'318 mit 504'734.94
SELECT 'nur bestell_id' AS join_keys, COUNT(*) AS row_count, SUM(r.retourwert) AS returned
FROM   RETOURE.RAW.RETOURE r
JOIN   ARBEIT.CORE.BESTELLPOSITION p ON p.bestell_id = r.bestell_id
WHERE  r.retourdatum < DATE '2026-01-01'
UNION ALL
SELECT 'bestell_id und artikel_id', COUNT(*), SUM(r.retourwert)
FROM   RETOURE.RAW.RETOURE r
JOIN   ARBEIT.CORE.BESTELLPOSITION p
       ON p.bestell_id = r.bestell_id AND p.artikel_id = r.artikel_id
WHERE  r.retourdatum < DATE '2026-01-01';
