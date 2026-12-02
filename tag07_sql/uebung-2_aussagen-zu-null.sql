-- Sechs Aussagen zu NULL
-- Format: Aussagen prüfen | Richtzeit: 10 Minuten, danach 5 Minuten Plenum | Sozialform: 4 Minuten allein, 3 Minuten zu zweit, 3 Minuten Prüfung
-- Tipps und Lösung: Lösungen/tag07_sql/uebung-2_aussagen-zu-null.md

-- ---------------------------------------------------------------
-- Ausgangslage
-- Ihr Team sammelt Faustregeln für das Prüfen generierter Queries. Sechs
-- Aussagen zu NULL, Joins und Aggregaten stehen zur Wahl. Bevor sie auf die
-- Liste kommen, prüfen Sie sie am Kursstand.

-- ---------------------------------------------------------------
-- Daten
-- ARBEIT.CORE.ARTIKEL, ARBEIT.CORE.BESTELLUNG, ARBEIT.CORE.BESTELLPOSITION,
-- ARBEIT.CORE.KUNDE

-- ---------------------------------------------------------------
-- Frage
-- Welche Aussagen stimmen, welche nicht, und welche hängen von der Frage ab?

-- ---------------------------------------------------------------
-- Ergebnis
-- Je Aussage ein Urteil (stimmt, stimmt nicht, kommt darauf an) mit einem
-- Satz Begründung. Jede falsche Aussage in einer Zeile richtiggestellt.


-- ---------------------------------------------------------------
-- Die sechs Aussagen
-- 1  GROUP BY kategorie liefert eine Zeile mehr, als COUNT(DISTINCT kategorie)
--    zählt.
-- 2  WHERE kategorie IN ('Jeans', NULL) findet die Jeans und die 60 Artikel
--    ohne Kategorie.
-- 3  SUM(CASE WHEN b.status = 'storniert' THEN p.umsatz END) liefert den
--    Umsatz der stornierten Bestellungen, obwohl ELSE fehlt.
-- 4  Bei BESTELLUNG b LEFT JOIN KUNDE k ist es gleichgültig, ob die
--    Bedingung k.segment = 'neu' im ON oder im WHERE steht.
-- 5  Nach KUNDE k LEFT JOIN BESTELLUNG b liefert COUNT(*) für einen Kunden
--    ohne Bestellung 0.
-- 6  AVG(r.revenue) nach KUNDE k LEFT JOIN (Umsatz je Kunde) r ist der
--    durchschnittliche Umsatz je Kunde.


-- ---------------------------------------------------------------
-- Schritt 1 · Urteil ohne Ausführen (4 Minuten allein, 3 Minuten zu zweit)
-- Aussage   Urteil   Begründung in einem Satz
-- 1         ...      ...
-- 2         ...      ...
-- 3         ...      ...
-- 4         ...      ...
-- 5         ...      ...
-- 6         ...      ...


-- ---------------------------------------------------------------
-- Schritt 2 · Prüfung (3 Minuten)
-- Führen Sie die Queries erst aus, wenn Ihre Urteile notiert sind.

-- Aussage 1
SELECT (SELECT COUNT(DISTINCT kategorie) FROM ARBEIT.CORE.ARTIKEL) AS distinct_categories,
       (SELECT COUNT(*)
        FROM  (SELECT kategorie FROM ARBEIT.CORE.ARTIKEL GROUP BY kategorie)) AS category_groups;

-- Aussage 2
SELECT SUM(CASE WHEN kategorie IN ('Jeans', NULL) THEN 1 ELSE 0 END) AS in_list_matches,
       SUM(CASE WHEN kategorie = 'Jeans' THEN 1 ELSE 0 END)           AS jeans,
       SUM(CASE WHEN kategorie IS NULL THEN 1 ELSE 0 END)             AS without_category
FROM   ARBEIT.CORE.ARTIKEL;

-- Aussage 3
SELECT SUM(CASE WHEN b.status = 'storniert' THEN p.umsatz END) AS cancelled_revenue
FROM   ARBEIT.CORE.BESTELLPOSITION p
JOIN   ARBEIT.CORE.BESTELLUNG b ON b.bestell_id = p.bestell_id;

-- Aussage 4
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

-- Aussage 5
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

-- Aussage 6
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
       ROUND(AVG(COALESCE(r.revenue, 0)), 2) AS avg_revenue_all_customers
FROM   ARBEIT.CORE.KUNDE k
LEFT JOIN revenue_per_customer r ON r.kunde_id = k.kunde_id;


-- ---------------------------------------------------------------
-- Schritt 3 · Richtigstellen
-- Schreiben Sie jede Aussage, die nicht stimmt, in einer Zeile richtig.
-- Bei «kommt darauf an»: Wovon hängt es ab?
-- ...
