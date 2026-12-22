-- Lösung: Die drei stärksten Kategorien je Monat
-- Zuerst allein, dann zu zweit, 7 Minuten
-- Aufgabe: tag07_sql/uebung-1_reihenfolge-der-auswertung.sql
-- Tipps und Erläuterungen: Lösungen/tag07_sql/uebung-1_reihenfolge-der-auswertung.md

-- ---------------------------------------------------------------
-- Kurzfassung
-- Reihenfolge der Auswertung: D FROM mit JOIN, F WHERE, C GROUP BY,
-- G Window Function, B QUALIFY, E SELECT (Ausgabe), A ORDER BY.
-- Fassung 2 und 3 laufen, Fassung 1 und 4 brechen ab.


-- ---------------------------------------------------------------
-- Schritt 2: Vier Versuche
-- Fassung 1 bricht ab: Window Functions werden nach WHERE, GROUP BY und
-- HAVING berechnet; in WHERE gibt es den Rang noch nicht. (Hier nicht ausgeführt.)

-- Fassung 2 läuft in Snowflake und DuckDB: Der Alias month_nr steht für einen
-- Ausdruck ohne Aggregat. PostgreSQL und SQL Server lehnen ihn ab.
-- erwartet: eine Zeile, Monat 12, 599'351.83
SELECT MONTH(b.bestelltag) AS month_nr, SUM(p.umsatz) AS revenue
FROM   ARBEIT.CORE.BESTELLPOSITION p
JOIN   ARBEIT.CORE.BESTELLUNG b ON b.bestell_id = p.bestell_id
WHERE  month_nr = 12
  AND  b.status IS DISTINCT FROM 'storniert'
GROUP  BY MONTH(b.bestelltag);

-- Fassung 3: HAVING filtert nach der Gruppierung
-- erwartet: 3 Zeilen, Outerwear & Coats 73'856.10, Jeans 69'319.95, Sweaters 50'991.66
SELECT a.kategorie, SUM(p.umsatz) AS revenue
FROM   ARBEIT.CORE.BESTELLPOSITION p
JOIN   ARBEIT.CORE.BESTELLUNG b ON b.bestell_id = p.bestell_id
JOIN   ARBEIT.CORE.ARTIKEL a    ON a.artikel_id = p.artikel_id
WHERE  MONTH(b.bestelltag) = 12
  AND  b.status IS DISTINCT FROM 'storniert'
GROUP  BY a.kategorie
HAVING SUM(p.umsatz) > 50000
ORDER  BY revenue DESC;

-- Fassung 4 bricht ab: WHERE wirkt auf einzelne Zeilen, vor der Gruppierung;
-- eine Summe gibt es dort noch nicht. (Hier nicht ausgeführt.)


-- ---------------------------------------------------------------
-- Schritt 3: Die Query in der richtigen Schreibweise
-- erwartet: 36 Zeilen (12 Monate mal 3); Dezember wie Fassung 3
SELECT MONTH(b.bestelltag) AS month_nr,
       a.kategorie,
       SUM(p.umsatz)       AS revenue,
       RANK() OVER (PARTITION BY MONTH(b.bestelltag)
                    ORDER BY SUM(p.umsatz) DESC) AS revenue_rank
FROM   ARBEIT.CORE.BESTELLPOSITION p
JOIN   ARBEIT.CORE.BESTELLUNG b ON b.bestell_id = p.bestell_id
JOIN   ARBEIT.CORE.ARTIKEL a    ON a.artikel_id = p.artikel_id
WHERE  b.status IS DISTINCT FROM 'storniert'
GROUP  BY MONTH(b.bestelltag), a.kategorie
QUALIFY revenue_rank <= 3
ORDER  BY month_nr, revenue_rank;

-- Zweiter Weg ohne QUALIFY: Rang in einer CTE, Filter danach in WHERE
-- erwartet: 36
WITH ranked AS (
    SELECT MONTH(b.bestelltag) AS month_nr,
           a.kategorie,
           RANK() OVER (PARTITION BY MONTH(b.bestelltag)
                        ORDER BY SUM(p.umsatz) DESC) AS revenue_rank
    FROM   ARBEIT.CORE.BESTELLPOSITION p
    JOIN   ARBEIT.CORE.BESTELLUNG b ON b.bestell_id = p.bestell_id
    JOIN   ARBEIT.CORE.ARTIKEL a    ON a.artikel_id = p.artikel_id
    WHERE  b.status IS DISTINCT FROM 'storniert'
    GROUP  BY MONTH(b.bestelltag), a.kategorie
)
SELECT COUNT(*) AS row_count
FROM   ranked
WHERE  revenue_rank <= 3;
