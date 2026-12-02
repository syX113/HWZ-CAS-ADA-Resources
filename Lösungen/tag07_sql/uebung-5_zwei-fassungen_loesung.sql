-- Lösung: Zwei Fassungen, ein Ergebnis
-- Format: Zwei Lösungen vergleichen | Richtzeit: 10 Minuten | Sozialform: zu zweit
-- Aufgabe: tag07_sql/uebung-5_zwei-fassungen.sql | Tipps und Begründung: Lösungen/tag07_sql/uebung-5_zwei-fassungen.md

-- ---------------------------------------------------------------
-- Kurzfassung
-- Beide Fassungen liefern 27 Kategorien und 277'673.41 CHF für März 2025.
-- A filtert über DIM_DATUM statt auf der Fact Table und verbindet DIM_KUNDE
-- ohne Nutzen; B filtert auf f.datum_sid und verdichtet vor dem Join.


-- ---------------------------------------------------------------
-- Fassung A · erwartet 27 Zeilen
WITH fact AS (
    SELECT * FROM ARBEIT.MART.FAKT_BESTELLUNG
)
SELECT a.kategorie,
       SUM(f.umsatz) AS revenue
FROM   fact f
JOIN   ARBEIT.MART.DIM_DATUM d   ON d.datum_sid = f.datum_sid
JOIN   ARBEIT.MART.DIM_KUNDE k   ON k.kunde_sid = f.kunde_sid
JOIN   ARBEIT.MART.DIM_ARTIKEL a ON a.artikel_sid = f.artikel_sid
WHERE  YEAR(d.datum) = 2025 AND MONTH(d.datum) = 3
GROUP  BY a.kategorie
ORDER  BY revenue DESC;


-- ---------------------------------------------------------------
-- Fassung B · erwartet 27 Zeilen, Outerwear & Coats 35'842.36 zuoberst
WITH march AS (
    SELECT f.artikel_sid, SUM(f.umsatz) AS revenue
    FROM   ARBEIT.MART.FAKT_BESTELLUNG f
    WHERE  f.datum_sid BETWEEN 20250301 AND 20250331
    GROUP  BY f.artikel_sid
)
SELECT a.kategorie,
       SUM(m.revenue) AS revenue
FROM   march m
JOIN   ARBEIT.MART.DIM_ARTIKEL a ON a.artikel_sid = m.artikel_sid
GROUP  BY a.kategorie
ORDER  BY revenue DESC;


-- ---------------------------------------------------------------
-- Schritt 2 · Gegenprobe mit IS NOT DISTINCT FROM
-- erwartet: 27 · 27 · 0 · 0
WITH version_a AS (
    SELECT a.kategorie, SUM(f.umsatz) AS revenue
    FROM   ARBEIT.MART.FAKT_BESTELLUNG f
    JOIN   ARBEIT.MART.DIM_DATUM d   ON d.datum_sid = f.datum_sid
    JOIN   ARBEIT.MART.DIM_KUNDE k   ON k.kunde_sid = f.kunde_sid
    JOIN   ARBEIT.MART.DIM_ARTIKEL a ON a.artikel_sid = f.artikel_sid
    WHERE  YEAR(d.datum) = 2025 AND MONTH(d.datum) = 3
    GROUP  BY a.kategorie
),
version_b AS (
    SELECT a.kategorie, SUM(f.umsatz) AS revenue
    FROM   ARBEIT.MART.FAKT_BESTELLUNG f
    JOIN   ARBEIT.MART.DIM_ARTIKEL a ON a.artikel_sid = f.artikel_sid
    WHERE  f.datum_sid BETWEEN 20250301 AND 20250331
    GROUP  BY a.kategorie
)
SELECT (SELECT COUNT(*) FROM version_a)                     AS rows_a,
       (SELECT COUNT(*) FROM version_b)                     AS rows_b,
       (SELECT COUNT(*) FROM version_a x
        WHERE NOT EXISTS (SELECT 1 FROM version_b y
                          WHERE y.kategorie IS NOT DISTINCT FROM x.kategorie
                            AND y.revenue = x.revenue))    AS only_in_a,
       (SELECT COUNT(*) FROM version_b y
        WHERE NOT EXISTS (SELECT 1 FROM version_a x
                          WHERE x.kategorie IS NOT DISTINCT FROM y.kategorie
                            AND x.revenue = y.revenue))    AS only_in_b;

-- Mit = statt IS NOT DISTINCT FROM meldet die Gegenprobe je 1 Abweichung:
-- die Gruppe ohne Kategorie (276.55 CHF). erwartet: 1 · 1
WITH version_a AS (
    SELECT a.kategorie, SUM(f.umsatz) AS revenue
    FROM   ARBEIT.MART.FAKT_BESTELLUNG f
    JOIN   ARBEIT.MART.DIM_DATUM d   ON d.datum_sid = f.datum_sid
    JOIN   ARBEIT.MART.DIM_ARTIKEL a ON a.artikel_sid = f.artikel_sid
    WHERE  YEAR(d.datum) = 2025 AND MONTH(d.datum) = 3
    GROUP  BY a.kategorie
),
version_b AS (
    SELECT a.kategorie, SUM(f.umsatz) AS revenue
    FROM   ARBEIT.MART.FAKT_BESTELLUNG f
    JOIN   ARBEIT.MART.DIM_ARTIKEL a ON a.artikel_sid = f.artikel_sid
    WHERE  f.datum_sid BETWEEN 20250301 AND 20250331
    GROUP  BY a.kategorie
)
SELECT (SELECT COUNT(*) FROM version_a x
        WHERE NOT EXISTS (SELECT 1 FROM version_b y
                          WHERE y.kategorie = x.kategorie AND y.revenue = x.revenue)) AS only_in_a,
       (SELECT COUNT(*) FROM version_b y
        WHERE NOT EXISTS (SELECT 1 FROM version_a x
                          WHERE x.kategorie = y.kategorie AND x.revenue = y.revenue)) AS only_in_b;


-- ---------------------------------------------------------------
-- Schritt 3 · Die Hebel
-- Kontrollwerte März: Zeilen der Fact Table, Summe, Gruppe ohne Kategorie
-- erwartet: 4'610 Zeilen, 277'673.41, ohne Kategorie 276.55
SELECT COUNT(*)      AS fact_rows,
       SUM(f.umsatz) AS revenue,
       SUM(CASE WHEN a.kategorie IS NULL THEN f.umsatz END) AS revenue_without_category
FROM   ARBEIT.MART.FAKT_BESTELLUNG f
JOIN   ARBEIT.MART.DIM_ARTIKEL a ON a.artikel_sid = f.artikel_sid
WHERE  f.datum_sid BETWEEN 20250301 AND 20250331;

-- Der Join mit DIM_KUNDE ändert nichts, weil jede kunde_sid der Fact
-- Table, auch -1, in DIM_KUNDE genau einmal vorkommt. erwartet: 0
SELECT COUNT(*) AS fact_rows_without_customer_row
FROM   ARBEIT.MART.FAKT_BESTELLUNG f
WHERE  NOT EXISTS (SELECT 1 FROM ARBEIT.MART.DIM_KUNDE k WHERE k.kunde_sid = f.kunde_sid);


-- ---------------------------------------------------------------
-- Schritt 4 · Query Profile, lokal mit EXPLAIN
-- Lokal statt Query Profile: der Plan von DuckDB (in Snowflake: Query Profile)
EXPLAIN
SELECT a.kategorie, SUM(f.umsatz) AS revenue
FROM   ARBEIT.MART.FAKT_BESTELLUNG f
JOIN   ARBEIT.MART.DIM_ARTIKEL a ON a.artikel_sid = f.artikel_sid
WHERE  f.datum_sid BETWEEN 20250301 AND 20250331
GROUP  BY a.kategorie;
