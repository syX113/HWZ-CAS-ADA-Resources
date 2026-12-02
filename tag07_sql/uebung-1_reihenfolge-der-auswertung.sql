-- Die drei stärksten Kategorien je Monat
-- Zuerst allein, dann zu zweit, 7 Minuten
-- Tipps und Lösung: Lösungen/tag07_sql/uebung-1_reihenfolge-der-auswertung.md

-- ---------------------------------------------------------------
-- Ausgangslage
-- Das Category Management bereitet die Sortimentsplanung 2026 vor und will
-- für jeden Monat 2025 die drei Kategorien mit dem höchsten Umsatz sehen,
-- ohne stornierte Bestellungen. Eine Kollegin aus dem Datenteam hat damit
-- begonnen und ist jetzt in den Ferien. In ihrem Worksheet liegen die
-- Bausteine der Query, noch nicht geordnet, und vier Versuche zu
-- Teilfragen. Sie übernehmen die Arbeit. Die Daten stehen in
-- ARBEIT.CORE.BESTELLUNG, ARBEIT.CORE.BESTELLPOSITION und ARBEIT.CORE.ARTIKEL.

-- ---------------------------------------------------------------
-- Aufgabe
-- In welcher Reihenfolge wertet die Datenbank die Klauseln aus, und welche
-- der vier Versuche in Schritt 2 laufen? Notieren Sie die Reihenfolge als
-- Folge von Buchstaben, zu jeder Fassung «läuft» oder «Fehler» mit einer
-- kurzen Begründung und die Zahl der Zeilen, die das Ergebnis haben wird.


-- ---------------------------------------------------------------
-- Schritt 1: Bausteine ordnen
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
-- Notieren Sie die Reihenfolge, in der die Datenbank auswertet, nicht die
-- Reihenfolge, in der man schreibt.
-- Ihre Reihenfolge: ...
-- Wie viele Zeilen erwarten Sie im Ergebnis? ...


-- ---------------------------------------------------------------
-- Schritt 2: Vier Versuche, vorher entscheiden
-- Notieren Sie zu jeder Fassung «läuft» oder «Fehler», bevor Sie ausführen.
-- Führen Sie danach jede Fassung einzeln aus und lesen Sie die Meldung.

-- Fassung 1: die drei stärksten Kategorien je Monat, Filter auf den Rang in WHERE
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

-- Fassung 2: Umsatz im Dezember, Filter auf den Monat über den Alias aus SELECT
SELECT MONTH(b.bestelltag) AS month_nr, SUM(p.umsatz) AS revenue
FROM   ARBEIT.CORE.BESTELLPOSITION p
JOIN   ARBEIT.CORE.BESTELLUNG b ON b.bestell_id = p.bestell_id
WHERE  month_nr = 12
  AND  b.status IS DISTINCT FROM 'storniert'
GROUP  BY MONTH(b.bestelltag);

-- Fassung 3: Kategorien mit mehr als 50'000 CHF Umsatz im Dezember, Filter mit HAVING
SELECT a.kategorie, SUM(p.umsatz) AS revenue
FROM   ARBEIT.CORE.BESTELLPOSITION p
JOIN   ARBEIT.CORE.BESTELLUNG b ON b.bestell_id = p.bestell_id
JOIN   ARBEIT.CORE.ARTIKEL a    ON a.artikel_id = p.artikel_id
WHERE  MONTH(b.bestelltag) = 12
  AND  b.status IS DISTINCT FROM 'storniert'
GROUP  BY a.kategorie
HAVING SUM(p.umsatz) > 50000
ORDER  BY revenue DESC;

-- Fassung 4: dieselbe Frage wie Fassung 3, Filter in WHERE
SELECT a.kategorie, SUM(p.umsatz) AS revenue
FROM   ARBEIT.CORE.BESTELLPOSITION p
JOIN   ARBEIT.CORE.BESTELLUNG b ON b.bestell_id = p.bestell_id
JOIN   ARBEIT.CORE.ARTIKEL a    ON a.artikel_id = p.artikel_id
WHERE  MONTH(b.bestelltag) = 12
  AND  b.status IS DISTINCT FROM 'storniert'
  AND  SUM(p.umsatz) > 50000
GROUP  BY a.kategorie;


-- ---------------------------------------------------------------
-- Schritt 3: Die Query aus Schritt 1 in der richtigen Schreibweise
-- Setzen Sie die Bausteine A bis F zusammen und führen Sie die Query aus.
-- Stimmt die Zahl der Zeilen mit Ihrer Erwartung überein?
