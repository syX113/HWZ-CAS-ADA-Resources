-- Lagerbestand plausibilisieren
-- Format: Zahl plausibilisieren | Richtzeit: 7 Minuten | Sozialform: einzeln, Abgleich zu zweit
-- Tipps und Lösung: Lösungen/tag07_sql/uebung-3_lagerbestand.md

-- ---------------------------------------------------------------
-- Ausgangslage
-- Ein Dashboard zeigt die Kachel «Lagerbestand 2025: 24'827'111 Stück». Der
-- Leiter Logistik meldet sich: Die zehn Verteilzentren hielten nie mehr als
-- rund 80'000 Stück. Die Zahl stammt aus SUM(bestand) über die ganze Tabelle.

-- ---------------------------------------------------------------
-- Daten
-- LAGER.RAW.BESTAND

-- ---------------------------------------------------------------
-- Frage
-- Was bedeutet 24'827'111, und welche Zahl gehört stattdessen auf die Kachel?

-- ---------------------------------------------------------------
-- Ergebnis
-- Der Grain der Tabelle, eine Erklärung der Kachelzahl, zwei zulässige
-- Kennzahlen mit der Frage, die jede beantwortet, und ein Satz zu den Tagen
-- ohne Daten.


-- ---------------------------------------------------------------
-- Schritt 1 · Grain nachweisen
-- Vermutung: eine Zeile je Tag, Artikel und Lager. Welche Zahlen müssen
-- gleich sein, wenn die Vermutung stimmt?
SELECT COUNT(*)                 AS row_count,
       (SELECT COUNT(*)
        FROM  (SELECT DISTINCT datum, artikel_id, lager_id
               FROM   LAGER.RAW.BESTAND)) AS day_article_warehouse_count,
       COUNT(DISTINCT datum)    AS day_count,
       COUNT(DISTINCT artikel_id) AS article_count
FROM   LAGER.RAW.BESTAND;


-- ---------------------------------------------------------------
-- Schritt 2 · Die Kachelzahl erklären
-- Ein Bestand ist ein Zustand an einem Tag. Was geschieht, wenn man ihn über
-- die Tage summiert? Rechnen Sie nach: Kachelzahl geteilt durch die Zahl der
-- Tage mit Daten.
SELECT SUM(bestand)                         AS tile_value,
       COUNT(DISTINCT datum)                AS day_count,
       SUM(bestand) / COUNT(DISTINCT datum) AS tile_value_per_day
FROM   LAGER.RAW.BESTAND;


-- ---------------------------------------------------------------
-- Schritt 3 · Zwei zulässige Kennzahlen
-- Ergänzen Sie die Lücken ???. Gesucht sind der Bestand am letzten Tag des
-- Jahres und der durchschnittliche Tagesbestand.
-- Grain von daily_stock: eine Zeile je Tag.
WITH daily_stock AS (
    SELECT datum, SUM(bestand) AS stock
    FROM   LAGER.RAW.BESTAND
    GROUP  BY datum
)
SELECT (SELECT stock FROM daily_stock WHERE datum = ???) AS stock_year_end,
       ROUND(???, 2)                                     AS avg_daily_stock
FROM   daily_stock;


-- ---------------------------------------------------------------
-- Schritt 4 · Tage ohne Daten
-- Der Kalender wird erzeugt, nicht gelesen (GENERATOR liefert 365 Zeilen).
-- Welche Tage fehlen in LAGER.RAW.BESTAND? Was zeigt die Kachel an diesen
-- Tagen, wenn sie «Bestand am Tag» heisst?
WITH calendar AS (
    SELECT DATE '2025-01-01'
           + CAST(ROW_NUMBER() OVER (ORDER BY SEQ4()) - 1 AS INTEGER) AS calendar_date
    FROM   TABLE(GENERATOR(ROWCOUNT => 365))
)
SELECT c.calendar_date AS missing_date
FROM   calendar c
WHERE  NOT EXISTS (SELECT 1 FROM LAGER.RAW.BESTAND b WHERE b.datum = c.calendar_date)
ORDER  BY c.calendar_date;
-- Ihr Satz zu den fehlenden Tagen: ...
