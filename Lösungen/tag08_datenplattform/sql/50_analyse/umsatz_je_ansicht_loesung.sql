-- Lösung: Sprint 4, alle Teams: Umsatz je Produktansicht, je Monat und Kategorie
-- Format: Lücke im Gerüst | Richtzeit: 15 Minuten | Sozialform: im Team, alle Teams dieselbe Datei
-- Aufgabe: tag08_datenplattform/sql/50_analyse/umsatz_je_ansicht.sql | Tipps und Begründung: Lösungen/tag08_datenplattform/sql/50_analyse/umsatz_je_ansicht.md
--
-- Frage             Wie viel Umsatz entsteht je Produktansicht, je Monat und
--                   Kategorie des Geschäftsjahres 2025?
-- Quellen           mart.fakt_bestellung (Batch), mart.fakt_ansicht (Event Stream),
--                   verbunden über die Conformed Dimensions dim_datum und dim_artikel
-- Ladeschnitt       1.1.2026, 00.00 Uhr Europe/Zurich, für beide Fact Tables gleich
-- Kontrollwert      336 Zeilen; Summe umsatz 4'299'423.38; Summe ansichten 259'269
-- Governance        classification vertraulich (strengste der Beiträge);
--                   freshness_slo verfügbar bis 07.00 des Folgetags (späteste)

USE DATABASE cas_ada;

-- ---------------------------------------------------------------
-- 1  Getrennt aggregieren, dann verbinden. Ein direkter JOIN der beiden Fact
--    Tables vervielfacht jede Bestellzeile mit jeder Ansichtszeile desselben
--    Monats und derselben Kategorie.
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
SELECT COALESCE(r.jahr, v.jahr)                    AS fiscal_year,
       COALESCE(r.monat, v.monat)                  AS month_no,
       COALESCE(r.category, v.category)            AS category,
       r.revenue,
       v.view_count,
       ROUND(r.revenue / NULLIF(v.view_count, 0), 2) AS revenue_per_view
FROM revenue r
FULL OUTER JOIN views v
  ON r.jahr = v.jahr AND r.monat = v.monat AND r.category = v.category
ORDER BY month_no, revenue DESC NULLS LAST;
-- Höchster Wert: Dezember, Outerwear & Coats, 47.99 CHF je Ansicht.
-- 12 Zeilen ohne Umsatz: Kategorie «unbekannt», die Ansichten der beiden
-- Inferred Members. Zeilen ohne Ansichten: keine.

-- ---------------------------------------------------------------
-- 2  Invarianten: Die Auswertung darf keine Kennzahl verändern.
--    Erwartet 4'299'423.38 und 259'269, gleich wie in den Fact Tables.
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
SELECT COUNT(*)                                          AS result_rows,       -- 336
       SUM(revenue)                                      AS result_revenue,
       (SELECT SUM(umsatz) FROM mart.fakt_bestellung)    AS fact_revenue,
       SUM(view_count)                                   AS result_views,
       (SELECT SUM(ansichten) FROM mart.fakt_ansicht)    AS fact_views
FROM result;

-- ---------------------------------------------------------------
-- 3  Gegenprobe, nicht als Auswertung verwenden: der direkte JOIN.
--    Summe umsatz 3'486'918'837.45, das 811-Fache des richtigen Werts.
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
-- 4  Darf das Ergebnis weitergegeben werden? Regel der Plattform: Eine Zelle
--    mit weniger als fünf Kunden ist nicht aggregiert genug. Kleinste Zelle:
--    1 Kunde; 4 Zellen liegen unter fünf.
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
