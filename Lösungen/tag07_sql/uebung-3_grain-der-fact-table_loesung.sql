-- Lösung: Grain der Fact Table
-- Format: Modellentwurf mit Entscheidung | Richtzeit: 8 Minuten | Sozialform: einzeln, Abgleich zu zweit
-- Aufgabe: tag07_sql/uebung-3_grain-der-fact-table.sql | Tipps und Begründung: Lösungen/tag07_sql/uebung-3_grain-der-fact-table.md

-- ---------------------------------------------------------------
-- Kurzfassung
-- Entwurf: Geschäftsprozess Bestellung; Grain eine Zeile je Position einer
-- nicht stornierten Bestellung; Dimensionen Datum, Kunde, Artikel, dazu
-- bestell_id und kanal als Degenerate Dimensions in der Fact Table;
-- Kennzahlen menge und umsatz (additiv). einzelpreis ist nicht additiv,
-- anzahl_artikel gehört zum Bestellkopf und vervielfacht sich je Position.


-- ---------------------------------------------------------------
-- Schritt 2 · Grain nachweisen
-- erwartet: 71'633 Positionen, 71'632 Kombinationen aus Tag, Kunde, Artikel
WITH valid_line AS (
    SELECT b.bestelltag, b.kunde_id, p.artikel_id, b.bestell_id, p.position_nr
    FROM   ARBEIT.CORE.BESTELLPOSITION p
    JOIN   ARBEIT.CORE.BESTELLUNG b ON b.bestell_id = p.bestell_id
    WHERE  b.status IS DISTINCT FROM 'storniert'
)
SELECT COUNT(*) AS line_count,
       (SELECT COUNT(*)
        FROM  (SELECT DISTINCT bestelltag, kunde_id, artikel_id
               FROM   valid_line)) AS day_customer_article_count
FROM   valid_line;


-- ---------------------------------------------------------------
-- Schritt 3 · Die Abweichung
-- erwartet: 2 Zeilen, dieselbe Bestellung, derselbe Artikel in zwei Positionen
WITH valid_line AS (
    SELECT b.bestelltag, b.kunde_id, p.artikel_id, b.bestell_id, p.position_nr
    FROM   ARBEIT.CORE.BESTELLPOSITION p
    JOIN   ARBEIT.CORE.BESTELLUNG b ON b.bestell_id = p.bestell_id
    WHERE  b.status IS DISTINCT FROM 'storniert'
)
SELECT v.*
FROM   valid_line v
JOIN  (SELECT bestelltag, kunde_id, artikel_id
       FROM   valid_line
       GROUP  BY bestelltag, kunde_id, artikel_id
       HAVING COUNT(*) > 1) d
  ON   d.bestelltag = v.bestelltag
 AND   d.kunde_id   = v.kunde_id
 AND   d.artikel_id = v.artikel_id
ORDER  BY v.position_nr;


-- ---------------------------------------------------------------
-- Schritt 4 · Mehrere Bestellungen eines Kunden am selben Tag
-- erwartet: 68 Kunden-Tage
SELECT COUNT(*) AS customer_days_with_several_orders
FROM  (SELECT b.bestelltag, b.kunde_id
       FROM   ARBEIT.CORE.BESTELLUNG b
       WHERE  b.status IS DISTINCT FROM 'storniert'
       GROUP  BY b.bestelltag, b.kunde_id
       HAVING COUNT(*) > 1);

-- Gegenprobe: Mit dem Grain Position bleibt die Zahl der Bestellungen
-- bestimmbar. erwartet: 49'446 Bestellungen
SELECT COUNT(DISTINCT b.bestell_id) AS order_count
FROM   ARBEIT.CORE.BESTELLPOSITION p
JOIN   ARBEIT.CORE.BESTELLUNG b ON b.bestell_id = p.bestell_id
WHERE  b.status IS DISTINCT FROM 'storniert';


-- ---------------------------------------------------------------
-- Schritt 5 · Status in Bestellung und Position
-- erwartet: 31 Positionen, alle aus den 25 Bestellungen ohne Status
SELECT b.status AS order_status,
       p.status AS line_status,
       COUNT(*) AS line_count
FROM   ARBEIT.CORE.BESTELLPOSITION p
JOIN   ARBEIT.CORE.BESTELLUNG b ON b.bestell_id = p.bestell_id
WHERE  p.status IS DISTINCT FROM b.status
GROUP  BY b.status, p.status
ORDER  BY line_count DESC, line_status;
