-- Grain der Fact Table
-- Zuerst allein, dann zu zweit, 8 Minuten
-- Tipps und Lösung: Lösungen/tag07_sql/uebung-3_grain-der-fact-table.md

-- ---------------------------------------------------------------
-- Ausgangslage
-- Der Verkauf will in seinem neuen Dashboard Umsatz, Menge und die Zahl der
-- Bestellungen sehen, gegliedert nach Tag, Kunde und Artikel. Der Leiter
-- Verkauf schlägt deshalb vor, die Fact Table gleich so zu bauen: eine Zeile
-- je Tag, Kunde und Artikel. Sie entwerfen das Modell, bevor jemand eine
-- Zeile SQL für die Ladung schreibt. Die Daten stehen in
-- ARBEIT.CORE.BESTELLUNG und ARBEIT.CORE.BESTELLPOSITION.

-- ---------------------------------------------------------------
-- Aufgabe
-- Lassen sich mit dem vorgeschlagenen Grain alle drei Kennzahlen auswerten?
-- Welchen Grain wählen Sie, und wo gehört der Status hin? Notieren Sie die
-- vier Entwurfsschritte in Stichworten, Ihren Grain mit den Zahlen aus
-- Schritt 2 und 3 und Ihre Entscheidung zum Status.


-- ---------------------------------------------------------------
-- Schritt 1: Entwurf in vier Schritten
-- Geschäftsprozess:  ...
-- Grain:             ...
-- Dimensionen:       ...
-- Kennzahlen:        ...  (je Kennzahl: additiv, semi-additiv oder nicht additiv)
-- Kandidaten für Kennzahlen: menge, umsatz, einzelpreis, anzahl_artikel.


-- ---------------------------------------------------------------
-- Schritt 2: Den Grain prüfen
-- Der Grain ist nur dann eine Zeile je Tag, Kunde und Artikel, wenn jede
-- Kombination höchstens einmal vorkommt. Notieren Sie vor dem Ausführen,
-- welche beiden Zahlen gleich sein müssten.
-- Die CTE valid_line hat eine Zeile je Position einer nicht stornierten Bestellung.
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
-- Schritt 3: Die Abweichung finden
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
-- Schritt 4: Bestellungen zählen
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
-- Schritt 5: Wo gehört der Status hin?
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
