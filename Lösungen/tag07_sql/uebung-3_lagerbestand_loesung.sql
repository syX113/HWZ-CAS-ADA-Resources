-- Lösung: Lagerbestand plausibilisieren
-- Format: Zahl plausibilisieren | Richtzeit: 7 Minuten | Sozialform: einzeln, Abgleich zu zweit
-- Aufgabe: tag07_sql/uebung-3_lagerbestand.sql | Tipps und Begründung: Lösungen/tag07_sql/uebung-3_lagerbestand.md

-- ---------------------------------------------------------------
-- Kurzfassung
-- 24'827'111 ist die Summe von 357 Tagesbeständen. Zulässig sind der Bestand
-- an einem Stichtag (31.12.2025: 79'024) und der durchschnittliche
-- Tagesbestand (69'543.73 über 357 Tage mit Daten).


-- ---------------------------------------------------------------
-- Schritt 1 · Grain
-- erwartet: 1'782'501 Zeilen und ebenso viele Kombinationen; 357 Tage; 4'993 Artikel
SELECT COUNT(*)                 AS row_count,
       (SELECT COUNT(*)
        FROM  (SELECT DISTINCT datum, artikel_id, lager_id
               FROM   LAGER.RAW.BESTAND)) AS day_article_warehouse_count,
       COUNT(DISTINCT datum)    AS day_count,
       COUNT(DISTINCT artikel_id) AS article_count
FROM   LAGER.RAW.BESTAND;


-- ---------------------------------------------------------------
-- Schritt 2 · Kachelzahl
-- erwartet: 24'827'111 über 357 Tage, also 69'543.73 je Tag
SELECT SUM(bestand)                                   AS tile_value,
       COUNT(DISTINCT datum)                          AS day_count,
       ROUND(SUM(bestand) / COUNT(DISTINCT datum), 2) AS tile_value_per_day
FROM   LAGER.RAW.BESTAND;


-- ---------------------------------------------------------------
-- Schritt 3 · Zwei zulässige Kennzahlen
-- erwartet: 79'024 am 31.12.2025, Durchschnitt 69'543.73
WITH daily_stock AS (
    SELECT datum, SUM(bestand) AS stock
    FROM   LAGER.RAW.BESTAND
    GROUP  BY datum
)
SELECT (SELECT stock FROM daily_stock WHERE datum = DATE '2025-12-31') AS stock_year_end,
       ROUND(AVG(stock), 2)                                         AS avg_daily_stock
FROM   daily_stock;

-- Bestand je Quartalsende: Stichtagswerte, keine Summen
-- erwartet: 64'080 · 69'261 · 74'839 · 79'024
SELECT datum, SUM(bestand) AS stock
FROM   LAGER.RAW.BESTAND
WHERE  datum IN (DATE '2025-03-31', DATE '2025-06-30', DATE '2025-09-30', DATE '2025-12-31')
GROUP  BY datum
ORDER  BY datum;


-- ---------------------------------------------------------------
-- Schritt 4 · Tage ohne Daten
-- erwartet: 8 Tage: 3.2., 4.2., 17.3., 6.4., 20.7., 9.9., 24.11., 8.12.2025
WITH calendar AS (
    SELECT DATE '2025-01-01'
           + CAST(ROW_NUMBER() OVER (ORDER BY SEQ4()) - 1 AS INTEGER) AS calendar_date
    FROM   TABLE(GENERATOR(ROWCOUNT => 365))
)
SELECT c.calendar_date AS missing_date
FROM   calendar c
WHERE  NOT EXISTS (SELECT 1 FROM LAGER.RAW.BESTAND b WHERE b.datum = c.calendar_date)
ORDER  BY c.calendar_date;
