-- Lösung: Sechs Aussagen zu NULL
-- Format: Aussagen prüfen | Richtzeit: 10 Minuten, danach 5 Minuten Plenum | Sozialform: 4 Minuten allein, 3 Minuten zu zweit, 3 Minuten Prüfung
-- Aufgabe: tag07_sql/uebung-2_aussagen-zu-null.sql | Tipps und Begründung: Lösungen/tag07_sql/uebung-2_aussagen-zu-null.md

-- ---------------------------------------------------------------
-- Kurzfassung
-- 1 stimmt, 2 stimmt nicht, 3 stimmt, 4 stimmt nicht, 5 stimmt nicht,
-- 6 kommt auf die Frage an. Jede Query prüft eine Aussage.


-- ---------------------------------------------------------------
-- Aussage 1 · stimmt · erwartet 26 und 27
-- COUNT(DISTINCT) übergeht NULL, GROUP BY bildet für NULL eine eigene Gruppe.
SELECT (SELECT COUNT(DISTINCT kategorie) FROM ARBEIT.CORE.ARTIKEL) AS distinct_categories,
       (SELECT COUNT(*)
        FROM  (SELECT kategorie FROM ARBEIT.CORE.ARTIKEL GROUP BY kategorie)) AS category_groups;


-- ---------------------------------------------------------------
-- Aussage 2 · stimmt nicht · erwartet 1'996, 1'996, 60
-- IN ist eine Kette von Vergleichen mit =. kategorie = NULL ist nie wahr.
SELECT SUM(CASE WHEN kategorie IN ('Jeans', NULL) THEN 1 ELSE 0 END) AS in_list_matches,
       SUM(CASE WHEN kategorie = 'Jeans' THEN 1 ELSE 0 END)           AS jeans,
       SUM(CASE WHEN kategorie IS NULL THEN 1 ELSE 0 END)             AS without_category
FROM   ARBEIT.CORE.ARTIKEL;

-- Richtig: Jeans und Artikel ohne Kategorie · erwartet 2'056
SELECT COUNT(*) AS article_count
FROM   ARBEIT.CORE.ARTIKEL
WHERE  kategorie = 'Jeans' OR kategorie IS NULL;


-- ---------------------------------------------------------------
-- Aussage 3 · stimmt · erwartet 740'262.21
-- Ohne ELSE liefert CASE für alle anderen Zeilen NULL, und SUM übergeht NULL.
SELECT SUM(CASE WHEN b.status = 'storniert' THEN p.umsatz END) AS cancelled_revenue
FROM   ARBEIT.CORE.BESTELLPOSITION p
JOIN   ARBEIT.CORE.BESTELLUNG b ON b.bestell_id = p.bestell_id;


-- ---------------------------------------------------------------
-- Aussage 4 · stimmt nicht · erwartet 58'110 und 11'820
-- Im ON bleibt jede Bestellung, nur das Segment ist bei Nicht-Neukunden leer.
-- Im WHERE fallen die ergänzten NULL-Zeilen weg, der LEFT JOIN wirkt wie INNER.
SELECT 'Bedingung im ON' AS condition_place, COUNT(*) AS row_count
FROM   ARBEIT.CORE.BESTELLUNG b
LEFT JOIN ARBEIT.CORE.KUNDE k
       ON k.kunde_id = b.kunde_id AND k.segment = 'neu'
UNION ALL
SELECT 'Bedingung im WHERE', COUNT(*)
FROM   ARBEIT.CORE.BESTELLUNG b
LEFT JOIN ARBEIT.CORE.KUNDE k
       ON k.kunde_id = b.kunde_id
WHERE  k.segment = 'neu';


-- ---------------------------------------------------------------
-- Aussage 5 · stimmt nicht · erwartet 51'187, 1, 107'802, 56'615
-- COUNT(*) zählt die ergänzte Zeile mit, COUNT(b.bestell_id) nur Bestellungen.
-- 56'615 sind die 58'110 Bestellungen ohne die 1'495 ohne Stammsatz.
-- Grain von per_customer: eine Zeile je Kunde im Stamm.
WITH per_customer AS (
    SELECT k.kunde_id,
           COUNT(*)            AS count_star,
           COUNT(b.bestell_id) AS count_order_id
    FROM   ARBEIT.CORE.KUNDE k
    LEFT JOIN ARBEIT.CORE.BESTELLUNG b ON b.kunde_id = k.kunde_id
    GROUP BY k.kunde_id
)
SELECT SUM(CASE WHEN count_order_id = 0 THEN 1 ELSE 0 END)    AS customers_without_orders,
       MAX(CASE WHEN count_order_id = 0 THEN count_star END)  AS count_star_without_orders,
       SUM(count_star)                                        AS sum_count_star,
       SUM(count_order_id)                                    AS sum_count_order_id
FROM   per_customer;


-- ---------------------------------------------------------------
-- Aussage 6 · kommt darauf an · erwartet 94'043, 37'798, 110.66, 44.48
-- AVG übergeht die NULL der Kunden ohne Umsatz: Durchschnitt je Kunde mit
-- Umsatz. Je Kunde im Stamm braucht es COALESCE.
-- Grain von revenue_per_customer: eine Zeile je Kunde mit Umsatz.
WITH revenue_per_customer AS (
    SELECT b.kunde_id, SUM(p.umsatz) AS revenue
    FROM   ARBEIT.CORE.BESTELLPOSITION p
    JOIN   ARBEIT.CORE.BESTELLUNG b ON b.bestell_id = p.bestell_id
    WHERE  b.status IS DISTINCT FROM 'storniert'
    GROUP BY b.kunde_id
)
SELECT COUNT(*)                              AS customer_count,
       COUNT(r.revenue)                      AS customers_with_revenue,
       ROUND(AVG(r.revenue), 2)              AS avg_revenue,
       ROUND(AVG(COALESCE(r.revenue, 0)), 2) AS avg_revenue_all_customers,
       SUM(r.revenue)                        AS revenue_with_master
FROM   ARBEIT.CORE.KUNDE k
LEFT JOIN revenue_per_customer r ON r.kunde_id = k.kunde_id;

-- Gegenprobe zu Aussage 6 · erwartet 1'045 Kunden, 116'831.80
-- Kunden ohne Stammsatz fehlen in beiden Durchschnitten.
-- 4'182'591.58 + 116'831.80 = 4'299'423.38
-- Grain von revenue_per_customer: eine Zeile je Kunde mit Umsatz.
WITH revenue_per_customer AS (
    SELECT b.kunde_id, SUM(p.umsatz) AS revenue
    FROM   ARBEIT.CORE.BESTELLPOSITION p
    JOIN   ARBEIT.CORE.BESTELLUNG b ON b.bestell_id = p.bestell_id
    WHERE  b.status IS DISTINCT FROM 'storniert'
    GROUP BY b.kunde_id
)
SELECT COUNT(*) AS customers_without_master, SUM(r.revenue) AS revenue_without_master
FROM   revenue_per_customer r
WHERE  NOT EXISTS (SELECT 1 FROM ARBEIT.CORE.KUNDE k WHERE k.kunde_id = r.kunde_id);
