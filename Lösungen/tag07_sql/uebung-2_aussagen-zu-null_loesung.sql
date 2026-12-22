-- Lösung: Sechs Aussagen zu NULL
-- Zuerst allein, dann zu zweit, 10 Minuten, danach 5 Minuten im Plenum
-- Aufgabe: tag07_sql/uebung-2_aussagen-zu-null.sql
-- Tipps und Erläuterungen: Lösungen/tag07_sql/uebung-2_aussagen-zu-null.md

-- ---------------------------------------------------------------
-- Kurzfassung
-- 1 stimmt nicht, 2 stimmt, 3 kommt auf die Frage an, 4 stimmt nicht,
-- 5 stimmt nicht, 6 stimmt. Jede Query prüft eine Aussage.


-- ---------------------------------------------------------------
-- Aussage 1 stimmt nicht
-- erwartet: 58'110 und 11'820
-- Im ON bleibt jede Bestellung, nur das Segment ist bei Kunden, die nicht
-- neu sind, leer. Im WHERE fallen die ergänzten NULL-Zeilen weg, der LEFT
-- JOIN wirkt wie ein INNER JOIN.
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
-- Aussage 2 stimmt
-- erwartet: 740'262.21
-- Ohne ELSE liefert CASE für alle anderen Zeilen NULL, und SUM übergeht NULL.
SELECT SUM(CASE WHEN b.status = 'storniert' THEN p.umsatz END) AS cancelled_revenue
FROM   ARBEIT.CORE.BESTELLPOSITION p
JOIN   ARBEIT.CORE.BESTELLUNG b ON b.bestell_id = p.bestell_id;


-- ---------------------------------------------------------------
-- Aussage 3 kommt darauf an
-- erwartet: 94'043, 37'798, 110.66 und 44.48
-- AVG übergeht die NULL der Kunden ohne Umsatz und liefert den Durchschnitt
-- je Kunde mit Umsatz. Für den Durchschnitt je Kunde im Stamm braucht es
-- COALESCE.
-- Die CTE revenue_per_customer hat eine Zeile je Kunde mit Umsatz.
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

-- Gegenprobe zu Aussage 3
-- erwartet: 1'045 Kunden mit 116'831.80
-- Kunden ohne Stammsatz fehlen in beiden Durchschnitten.
-- 4'182'591.58 plus 116'831.80 ergibt 4'299'423.38.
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


-- ---------------------------------------------------------------
-- Aussage 4 stimmt nicht
-- erwartet: 1'996, 1'996 und 60
-- IN ist eine Kette von Vergleichen mit =. kategorie = NULL ist nie wahr.
SELECT SUM(CASE WHEN kategorie IN ('Jeans', NULL) THEN 1 ELSE 0 END) AS in_list_matches,
       SUM(CASE WHEN kategorie = 'Jeans' THEN 1 ELSE 0 END)           AS jeans,
       SUM(CASE WHEN kategorie IS NULL THEN 1 ELSE 0 END)             AS without_category
FROM   ARBEIT.CORE.ARTIKEL;

-- Richtig: Jeans und Artikel ohne Kategorie
-- erwartet: 2'056
SELECT COUNT(*) AS article_count
FROM   ARBEIT.CORE.ARTIKEL
WHERE  kategorie = 'Jeans' OR kategorie IS NULL;


-- ---------------------------------------------------------------
-- Aussage 5 stimmt nicht
-- erwartet: 51'187, 1, 107'802 und 56'615
-- COUNT(*) zählt die ergänzte Zeile mit, COUNT(b.bestell_id) nur Bestellungen.
-- 56'615 sind die 58'110 Bestellungen ohne die 1'495 ohne Stammsatz.
-- Die CTE per_customer hat eine Zeile je Kunde im Stamm.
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
-- Aussage 6 stimmt
-- erwartet: 26 und 27
-- COUNT(DISTINCT) übergeht NULL, GROUP BY bildet für NULL eine eigene Gruppe.
SELECT (SELECT COUNT(DISTINCT kategorie) FROM ARBEIT.CORE.ARTIKEL) AS distinct_categories,
       (SELECT COUNT(*)
        FROM  (SELECT kategorie FROM ARBEIT.CORE.ARTIKEL GROUP BY kategorie)) AS category_groups;
