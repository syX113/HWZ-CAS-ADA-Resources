-- Grain der Fact Table
-- Format: Modellentwurf mit Entscheidung | Richtzeit: 8 Minuten | Sozialform: einzeln, Abgleich zu zweit
-- Tipps und Lösung: Lösungen/tag07_sql/uebung-3_grain-der-fact-table.md

-- ---------------------------------------------------------------
-- Ausgangslage
-- Der Verkauf wünscht eine Fact Table «Bestellungen» und gibt den Grain vor:
-- eine Zeile je Tag, Kunde und Artikel. Daraus sollen Umsatz, Menge und die
-- Zahl der Bestellungen auswertbar sein. Sie entwerfen das Modell, bevor
-- jemand eine Zeile SQL für die Ladung schreibt.

-- ---------------------------------------------------------------
-- Daten
-- ARBEIT.CORE.BESTELLUNG, ARBEIT.CORE.BESTELLPOSITION

-- ---------------------------------------------------------------
-- Frage
-- Trägt der vorgeschlagene Grain die drei Kennzahlen? Welchen Grain wählen
-- Sie, und wo gehört der Status hin?

-- ---------------------------------------------------------------
-- Ergebnis
-- Die vier Entwurfsschritte als Stichworte, Ihr Grain mit dem Nachweis aus
-- Schritt 2 und 3, eine Entscheidung zum Status.


-- ---------------------------------------------------------------
-- Schritt 1 · Entwurf in vier Schritten
-- Geschäftsprozess:  ...
-- Grain:             ...
-- Dimensionen:       ...
-- Kennzahlen:        ...  (je Kennzahl: additiv, semi-additiv oder nicht additiv)
-- Kandidaten für Kennzahlen: menge, umsatz, einzelpreis, anzahl_artikel.


-- ---------------------------------------------------------------
-- Schritt 2 · Grain nachweisen
-- Ein Grain ist nur dann eine Zeile je Tag, Kunde und Artikel, wenn jede
-- Kombination höchstens einmal vorkommt. Notieren Sie vor dem Ausführen,
-- welche beiden Zahlen gleich sein müssten.
-- Grain von valid_line: eine Zeile je Position einer nicht stornierten Bestellung.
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
-- Schritt 3 · Die Abweichung finden
-- Welche Kombination kommt mehrfach vor, und warum?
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
 AND   d.artikel_id = v.artikel_id;


-- ---------------------------------------------------------------
-- Schritt 4 · Bestellungen zählen
-- Lässt sich die Zahl der Bestellungen aus einer Tabelle mit dem Grain Tag,
-- Kunde und Artikel noch richtig bestimmen? Die Query zählt die Fälle, in
-- denen ein Kunde am selben Tag mehrere Bestellungen aufgegeben hat.
SELECT COUNT(*) AS customer_days_with_several_orders
FROM  (SELECT b.bestelltag, b.kunde_id
       FROM   ARBEIT.CORE.BESTELLUNG b
       WHERE  b.status IS DISTINCT FROM 'storniert'
       GROUP  BY b.bestelltag, b.kunde_id
       HAVING COUNT(*) > 1);
-- Ihr Grain mit Begründung: ...


-- ---------------------------------------------------------------
-- Schritt 5 · Wo gehört der Status hin?
-- Der Status steht in der Bestellung und in jeder Position. Die Query
-- zählt Positionen, deren Status vom Status ihrer Bestellung abweicht.
-- Welche Anomalie aus der Normalisierung (Tag 4) zeigt sich, und wo führen
-- Sie den Status im Modell?
SELECT b.status AS order_status,
       p.status AS line_status,
       COUNT(*) AS line_count
FROM   ARBEIT.CORE.BESTELLPOSITION p
JOIN   ARBEIT.CORE.BESTELLUNG b ON b.bestell_id = p.bestell_id
WHERE  p.status IS DISTINCT FROM b.status
GROUP  BY b.status, p.status
ORDER  BY line_count DESC;
-- Ihre Entscheidung: ...
