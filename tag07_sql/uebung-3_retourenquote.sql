-- Retourenquote je Monat
-- Format: Grain für zwei Fachfragen begründen | Richtzeit: 15 Minuten, danach 10 Minuten Plenum | Sozialform: Gruppen zu dritt
-- Tipps und Lösung: Lösungen/tag07_sql/uebung-3_retourenquote.md

-- ---------------------------------------------------------------
-- Ausgangslage
-- An Tag 8 baut Team D die Fact Table FAKT_RETOURE. Die Geschäftsleitung
-- will monatlich die Retourenquote sehen: Retourenwert im Verhältnis zum
-- Umsatz. Zwei Abteilungen lesen dieselbe Zahl. Die Logistik plant damit das
-- Personal im Retourenlager. Das Kategorie-Management beurteilt damit, welche
-- Artikel zurückkommen.

-- ---------------------------------------------------------------
-- Daten
-- RETOURE.RAW.RETOURE, ARBEIT.CORE.BESTELLUNG, ARBEIT.CORE.BESTELLPOSITION

-- ---------------------------------------------------------------
-- Frage
-- Welchen Grain bekommt FAKT_RETOURE, welches Datum bestimmt den Monat einer
-- Retoure, und wo entsteht die Quote?

-- ---------------------------------------------------------------
-- Ergebnis
-- Ein Entwurf auf einer Seite: Grain in einem Satz, Datum je Abteilung mit
-- Begründung, Rechenweg der Quote und eine Frage, die der Entwurf nicht
-- beantwortet. Mehr als eine Lösung ist vertretbar.


-- ---------------------------------------------------------------
-- Schritt 1 · Was beschreibt eine Zeile? (3 Minuten)
-- Vergleichen Sie die Zählungen. Was ist eine Retoure im Kursstand?
SELECT COUNT(*)                                         AS row_count,
       COUNT(DISTINCT retoure_id)                       AS return_ids,
       COUNT(DISTINCT bestell_id || '|' || artikel_id)  AS order_article_pairs,
       SUM(menge)                                       AS quantity,
       MIN(retourdatum)                                 AS first_return,
       MAX(retourdatum)                                 AS last_return
FROM   RETOURE.RAW.RETOURE;
-- Grain von FAKT_RETOURE: ...


-- ---------------------------------------------------------------
-- Schritt 2 · Welches Datum bestimmt den Monat? (5 Minuten)
-- Eine Retoure lässt sich dem Monat zuordnen, in dem sie eintrifft, oder dem
-- Monat, in dem die Bestellung aufgegeben wurde. Gezählt werden nur
-- Retouren bis zum Ladeschnitt am 1.1.2026.
-- Vorhersage vor dem Ausführen: In welchen Monaten liegen die beiden Quoten
-- am weitesten auseinander, und welche ist dort tiefer?
-- ...
-- Grain von revenue: ein Monat. Umsatz nicht stornierter Bestellungen nach Bestellmonat.
WITH revenue AS (
    SELECT MONTH(b.bestelltag) AS month_nr, SUM(p.umsatz) AS revenue
    FROM   ARBEIT.CORE.BESTELLPOSITION p
    JOIN   ARBEIT.CORE.BESTELLUNG b ON b.bestell_id = p.bestell_id
    WHERE  b.status IS DISTINCT FROM 'storniert'
    GROUP BY MONTH(b.bestelltag)
),
-- Grain von by_return_month: ein Monat. Retourenwert nach Eingangsmonat.
by_return_month AS (
    SELECT MONTH(retourdatum) AS month_nr, SUM(retourwert) AS returned
    FROM   RETOURE.RAW.RETOURE
    WHERE  retourdatum < DATE '2026-01-01'
    GROUP BY MONTH(retourdatum)
),
-- Grain von by_order_month: ein Monat. Retourenwert nach Bestellmonat.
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


-- ---------------------------------------------------------------
-- Schritt 3 · Entwurf (7 Minuten)
-- a) Welches Datum braucht die Logistik, welches das Kategorie-Management?
--    Begründen Sie mit der Frage, die jede Abteilung stellt.
-- b) Welche Keys braucht FAKT_RETOURE, damit Ihre Wahl aus a) möglich ist?
-- c) Wo entsteht die Quote: als Spalte in FAKT_RETOURE, in einer Tabelle je
--    Monat oder erst in der Query? Begründen Sie mit der Kennzahlenart.
-- d) Welche Frage beantwortet Ihr Entwurf nicht?
-- a) ...
-- b) ...
-- c) ...
-- d) ...
