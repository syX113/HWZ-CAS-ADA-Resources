-- Sechs Aussagen zu NULL
-- Zuerst allein, dann zu zweit, 10 Minuten, danach 5 Minuten im Plenum
-- Tipps und Lösung: Lösungen/tag07_sql/uebung-2_aussagen-zu-null.md

-- ---------------------------------------------------------------
-- Ausgangslage
-- Das Datenteam führt im Wiki eine Checkliste für Code Reviews. Ein Kollege
-- schlägt sechs Faustregeln zu NULL, Joins und Aggregaten vor, die er aus
-- Antworten eines KI-Assistenten gesammelt hat. Bevor sie in die Checkliste
-- kommen, prüfen Sie sie am Datenbestand. Sie arbeiten mit
-- ARBEIT.CORE.ARTIKEL, ARBEIT.CORE.BESTELLUNG, ARBEIT.CORE.BESTELLPOSITION
-- und ARBEIT.CORE.KUNDE.

-- ---------------------------------------------------------------
-- Aufgabe
-- Welche Aussagen stimmen, welche nicht, und welche hängen von der Frage ab?
-- Urteilen Sie zuerst allein, ohne etwas auszuführen, vergleichen Sie dann
-- zu zweit und prüfen Sie zuletzt mit den Queries. Notieren Sie zu jeder
-- Aussage Ihr Urteil mit einer kurzen Begründung und schreiben Sie jede
-- Aussage, die nicht stimmt, richtig.


-- ---------------------------------------------------------------
-- Die sechs Aussagen
-- 1  Bei BESTELLUNG b LEFT JOIN KUNDE k ist es gleichgültig, ob die
--    Bedingung k.segment = 'neu' im ON oder im WHERE steht.
-- 2  SUM(CASE WHEN b.status = 'storniert' THEN p.umsatz END) liefert den
--    Umsatz der stornierten Bestellungen, obwohl ELSE fehlt.
-- 3  AVG(r.revenue) nach KUNDE k LEFT JOIN (Umsatz je Kunde) r ist der
--    durchschnittliche Umsatz je Kunde.
-- 4  WHERE kategorie IN ('Jeans', NULL) findet die Jeans und die 60 Artikel
--    ohne Kategorie.
-- 5  Nach KUNDE k LEFT JOIN BESTELLUNG b liefert COUNT(*) für einen Kunden
--    ohne Bestellung 0.
-- 6  In ARBEIT.CORE.ARTIKEL liefert GROUP BY kategorie eine Zeile mehr, als
--    COUNT(DISTINCT kategorie) zählt.


-- ---------------------------------------------------------------
-- Schritt 1: Urteilen, ohne auszuführen
-- Urteil: stimmt, stimmt nicht oder kommt darauf an.
-- Aussage   Urteil   Begründung
-- 1         ...      ...
-- 2         ...      ...
-- 3         ...      ...
-- 4         ...      ...
-- 5         ...      ...
-- 6         ...      ...


-- ---------------------------------------------------------------
-- Schritt 2: Prüfen
-- Führen Sie die Queries erst aus, wenn Ihre Urteile notiert sind.

-- Aussage 1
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

-- Aussage 2
SELECT SUM(CASE WHEN b.status = 'storniert' THEN p.umsatz END) AS cancelled_revenue
FROM   ARBEIT.CORE.BESTELLPOSITION p
JOIN   ARBEIT.CORE.BESTELLUNG b ON b.bestell_id = p.bestell_id;

-- Aussage 3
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
       ROUND(AVG(COALESCE(r.revenue, 0)), 2) AS avg_revenue_all_customers
FROM   ARBEIT.CORE.KUNDE k
LEFT JOIN revenue_per_customer r ON r.kunde_id = k.kunde_id;

-- Aussage 4
SELECT SUM(CASE WHEN kategorie IN ('Jeans', NULL) THEN 1 ELSE 0 END) AS in_list_matches,
       SUM(CASE WHEN kategorie = 'Jeans' THEN 1 ELSE 0 END)           AS jeans,
       SUM(CASE WHEN kategorie IS NULL THEN 1 ELSE 0 END)             AS without_category
FROM   ARBEIT.CORE.ARTIKEL;

-- Aussage 5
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

-- Aussage 6
SELECT (SELECT COUNT(DISTINCT kategorie) FROM ARBEIT.CORE.ARTIKEL) AS distinct_categories,
       (SELECT COUNT(*)
        FROM  (SELECT kategorie FROM ARBEIT.CORE.ARTIKEL GROUP BY kategorie)) AS category_groups;


-- ---------------------------------------------------------------
-- Schritt 3: Richtigstellen
-- Schreiben Sie jede Aussage, die nicht stimmt, richtig. Bei «kommt darauf
-- an»: Wovon hängt es ab?
-- ...
