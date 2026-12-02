-- Die drei stärksten Kategorien je Monat
-- Format: Zeilen ordnen und Vorhersage | Richtzeit: 7 Minuten | Sozialform: einzeln, Abgleich zu zweit
-- Tipps und Lösung: Lösungen/tag07_sql/uebung-1_reihenfolge-der-auswertung.md

-- ---------------------------------------------------------------
-- Ausgangslage
-- Das Category Management will für jeden Monat 2025 die drei Kategorien mit
-- dem höchsten Umsatz sehen, ohne stornierte Bestellungen. Eine Kollegin hat
-- die Query geschrieben; beim Kopieren sind die Klauseln durcheinander
-- geraten.

-- ---------------------------------------------------------------
-- Daten
-- ARBEIT.CORE.BESTELLUNG, ARBEIT.CORE.BESTELLPOSITION, ARBEIT.CORE.ARTIKEL

-- ---------------------------------------------------------------
-- Frage
-- In welcher Reihenfolge wertet die Datenbank die Klauseln aus, und welche
-- der vier Fassungen in Schritt 2 laufen?

-- ---------------------------------------------------------------
-- Ergebnis
-- Die Reihenfolge als Buchstabenfolge, je Fassung «läuft» oder «Fehler» mit
-- einem Satz Begründung, die Zeilenzahl des Ergebnisses.


-- ---------------------------------------------------------------
-- Schritt 1 · Zeilen ordnen
-- Die sieben Bausteine der Query, ungeordnet:
--   A  ORDER BY month_nr, revenue_rank
--   B  QUALIFY revenue_rank <= 3
--   C  GROUP BY MONTH(b.bestelltag), a.kategorie
--   D  FROM ARBEIT.CORE.BESTELLPOSITION p
--        JOIN ARBEIT.CORE.BESTELLUNG b ON b.bestell_id = p.bestell_id
--        JOIN ARBEIT.CORE.ARTIKEL a    ON a.artikel_id = p.artikel_id
--   E  SELECT MONTH(b.bestelltag) AS month_nr, a.kategorie,
--             SUM(p.umsatz) AS revenue,
--             RANK() OVER (PARTITION BY MONTH(b.bestelltag)
--                          ORDER BY SUM(p.umsatz) DESC) AS revenue_rank
--   F  WHERE b.status IS DISTINCT FROM 'storniert'
--   G  (Berechnung der Window Function RANK)
-- Notieren Sie die Reihenfolge der Auswertung, nicht der Schreibweise.
-- Ihre Reihenfolge: ...
-- Wie viele Zeilen erwarten Sie im Ergebnis? ...


-- ---------------------------------------------------------------
-- Schritt 2 · Vier Fassungen, vorher entscheiden
-- Notieren Sie je Fassung «läuft» oder «Fehler», bevor Sie ausführen.
-- Führen Sie danach jede Fassung einzeln aus und lesen Sie die Meldung.

-- Fassung 1: Filter auf den Monat über den Alias aus SELECT
SELECT MONTH(b.bestelltag) AS month_nr, SUM(p.umsatz) AS revenue
FROM   ARBEIT.CORE.BESTELLPOSITION p
JOIN   ARBEIT.CORE.BESTELLUNG b ON b.bestell_id = p.bestell_id
WHERE  month_nr = 12
  AND  b.status IS DISTINCT FROM 'storniert'
GROUP  BY MONTH(b.bestelltag);

-- Fassung 2: Kategorien über 50'000 im Dezember, Filter in WHERE
SELECT a.kategorie, SUM(p.umsatz) AS revenue
FROM   ARBEIT.CORE.BESTELLPOSITION p
JOIN   ARBEIT.CORE.BESTELLUNG b ON b.bestell_id = p.bestell_id
JOIN   ARBEIT.CORE.ARTIKEL a    ON a.artikel_id = p.artikel_id
WHERE  MONTH(b.bestelltag) = 12
  AND  b.status IS DISTINCT FROM 'storniert'
  AND  SUM(p.umsatz) > 50000
GROUP  BY a.kategorie;

-- Fassung 3: dieselbe Frage mit HAVING
SELECT a.kategorie, SUM(p.umsatz) AS revenue
FROM   ARBEIT.CORE.BESTELLPOSITION p
JOIN   ARBEIT.CORE.BESTELLUNG b ON b.bestell_id = p.bestell_id
JOIN   ARBEIT.CORE.ARTIKEL a    ON a.artikel_id = p.artikel_id
WHERE  MONTH(b.bestelltag) = 12
  AND  b.status IS DISTINCT FROM 'storniert'
GROUP  BY a.kategorie
HAVING SUM(p.umsatz) > 50000
ORDER  BY revenue DESC;

-- Fassung 4: die drei stärksten Kategorien je Monat, Filter auf den Rang in WHERE
SELECT MONTH(b.bestelltag) AS month_nr, a.kategorie, SUM(p.umsatz) AS revenue,
       RANK() OVER (PARTITION BY MONTH(b.bestelltag)
                    ORDER BY SUM(p.umsatz) DESC) AS revenue_rank
FROM   ARBEIT.CORE.BESTELLPOSITION p
JOIN   ARBEIT.CORE.BESTELLUNG b ON b.bestell_id = p.bestell_id
JOIN   ARBEIT.CORE.ARTIKEL a    ON a.artikel_id = p.artikel_id
WHERE  b.status IS DISTINCT FROM 'storniert'
  AND  RANK() OVER (PARTITION BY MONTH(b.bestelltag)
                    ORDER BY SUM(p.umsatz) DESC) <= 3
GROUP  BY MONTH(b.bestelltag), a.kategorie;


-- ---------------------------------------------------------------
-- Schritt 3 · Die Query aus Schritt 1 in richtiger Schreibweise
-- Setzen Sie die Bausteine A bis F zusammen und führen Sie die Query aus.
-- Stimmt die Zeilenzahl mit Ihrer Erwartung überein?
