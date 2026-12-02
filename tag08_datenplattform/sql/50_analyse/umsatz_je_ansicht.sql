-- Sprint 4, alle Teams: Umsatz je Produktansicht, je Monat und Kategorie
-- Format: Lücke im Gerüst | Richtzeit: 15 Minuten | Sozialform: im Team, alle Teams dieselbe Datei
-- Tipps und Lösung: Lösungen/tag08_datenplattform/sql/50_analyse/umsatz_je_ansicht.md
--
-- Frage             Wie viel Umsatz entsteht je Produktansicht, je Monat und
--                   Kategorie des Geschäftsjahres 2025?
-- Quellen           mart.fakt_bestellung (Batch), mart.fakt_ansicht (Event Stream),
--                   verbunden über die Conformed Dimensions dim_datum und dim_artikel
-- Ladeschnitt       /* Lücke 1 */
-- Kontrollwert      336 Zeilen; Summen wie in den beiden Fact Tables (Abschnitt 2)
-- Governance        classification /* Lücke 1 */
--                   freshness_slo  /* Lücke 1 */
-- Aufgabe           6.1 bis 6.3 in sprint-4_galaxy-schema.md; vier Lücken

USE DATABASE cas_ada;

-- Lücke 1 (im Kopf): Ladeschnitt der beiden Fact Tables; classification und
--          freshness_slo des Ergebnisses aus den Angaben der Beiträge

-- ---------------------------------------------------------------
-- 1  Getrennt aggregieren, dann verbinden.
--    Lücke 2: Key des Ergebnisses. Bei einem FULL OUTER JOIN kann eine
--             Seite fehlen; die Keys kommen aus der Seite mit Wert.
--    Lücke 3: Join der beiden Teile über die gemeinsamen Keys
--    Lücke 4: Quotient. Was geschieht, wenn eine Zeile keine Ansichten hat?
WITH revenue AS (
  SELECT d.jahr, d.monat,
         COALESCE(a.kategorie, 'ohne Kategorie') AS category,
         SUM(f.umsatz)                           AS revenue
  FROM mart.fakt_bestellung f
  JOIN mart.dim_datum d   ON d.datum_sid = f.datum_sid
  JOIN mart.dim_artikel a ON a.artikel_sid = f.artikel_sid
  GROUP BY 1, 2, 3
), views AS (
  SELECT d.jahr, d.monat,
         COALESCE(a.kategorie, 'ohne Kategorie') AS category,
         SUM(f.ansichten)                        AS view_count
  FROM mart.fakt_ansicht f
  JOIN mart.dim_datum d   ON d.datum_sid = f.datum_sid
  JOIN mart.dim_artikel a ON a.artikel_sid = f.artikel_sid
  GROUP BY 1, 2, 3
)
SELECT /* Lücke 2 */                  AS fiscal_year,
       /* Lücke 2 */                  AS month_no,
       /* Lücke 2 */                  AS category,
       r.revenue,
       v.view_count,
       ROUND(/* Lücke 4 */, 2)        AS revenue_per_view
FROM revenue r
FULL OUTER JOIN views v
  ON /* Lücke 3 */
ORDER BY month_no, revenue DESC NULLS LAST;

-- ---------------------------------------------------------------
-- 2  Invarianten: Die Auswertung darf keine Kennzahl verändern. Die Summen
--    des Ergebnisses müssen gleich den Summen der Fact Tables sein.
WITH revenue AS (
  SELECT d.monat, COALESCE(a.kategorie, 'ohne Kategorie') AS category, SUM(f.umsatz) AS revenue
  FROM mart.fakt_bestellung f
  JOIN mart.dim_datum d ON d.datum_sid = f.datum_sid
  JOIN mart.dim_artikel a ON a.artikel_sid = f.artikel_sid
  GROUP BY 1, 2
), views AS (
  SELECT d.monat, COALESCE(a.kategorie, 'ohne Kategorie') AS category, SUM(f.ansichten) AS view_count
  FROM mart.fakt_ansicht f
  JOIN mart.dim_datum d ON d.datum_sid = f.datum_sid
  JOIN mart.dim_artikel a ON a.artikel_sid = f.artikel_sid
  GROUP BY 1, 2
), result AS (
  SELECT r.revenue, v.view_count
  FROM revenue r
  FULL OUTER JOIN views v ON r.monat = v.monat AND r.category = v.category
)
SELECT COUNT(*)                                          AS result_rows,
       SUM(revenue)                                      AS result_revenue,
       (SELECT SUM(umsatz) FROM mart.fakt_bestellung)    AS fact_revenue,
       SUM(view_count)                                   AS result_views,
       (SELECT SUM(ansichten) FROM mart.fakt_ansicht)    AS fact_views
FROM result;

-- ---------------------------------------------------------------
-- 3  Gegenprobe zu Aufgabe 6.2, nicht als Auswertung verwenden: der direkte
--    JOIN. Wievielfach ist die Summe zu hoch?
SELECT SUM(r.umsatz) AS inflated_revenue
FROM (SELECT d.monat, a.kategorie, f.umsatz
      FROM mart.fakt_bestellung f
      JOIN mart.dim_datum d ON d.datum_sid = f.datum_sid
      JOIN mart.dim_artikel a ON a.artikel_sid = f.artikel_sid) r
JOIN (SELECT d.monat, a.kategorie, f.ansichten
      FROM mart.fakt_ansicht f
      JOIN mart.dim_datum d ON d.datum_sid = f.datum_sid
      JOIN mart.dim_artikel a ON a.artikel_sid = f.artikel_sid) v
  ON r.monat = v.monat AND r.kategorie = v.kategorie;

-- ---------------------------------------------------------------
-- 4  Zu Aufgabe 6.3: Zellen, hinter denen weniger als fünf Kunden stehen
SELECT d.monat,
       COALESCE(a.kategorie, 'ohne Kategorie') AS category,
       COUNT(DISTINCT k.kunde_id)              AS customer_count
FROM mart.fakt_bestellung f
JOIN mart.dim_datum d   ON d.datum_sid = f.datum_sid
JOIN mart.dim_artikel a ON a.artikel_sid = f.artikel_sid
JOIN mart.dim_kunde k   ON k.kunde_sid = f.kunde_sid
GROUP BY 1, 2
HAVING COUNT(DISTINCT k.kunde_id) < 5
ORDER BY customer_count, d.monat;
