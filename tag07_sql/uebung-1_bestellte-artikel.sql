-- Bestellte Artikel
-- Format: Zeilenbilanz und Fehlersuche | Richtzeit: 8 Minuten | Sozialform: einzeln, Abgleich zu zweit
-- Tipps und Lösung: Lösungen/tag07_sql/uebung-1_bestellte-artikel.md

-- ---------------------------------------------------------------
-- Ausgangslage
-- Der Einkauf plant die Lagerkapazität 2026 und fragt, wie viele Artikel 2025
-- bestellt wurden. Ein Kollege liefert 159'446 mit dieser Query:
--
--   SELECT SUM(b.anzahl_artikel)
--   FROM   SHOP.RAW.BESTELLUNG b
--   JOIN   SHOP.RAW.BESTELLPOSITION p ON p.bestell_id = b.bestell_id;

-- ---------------------------------------------------------------
-- Daten
-- SHOP.RAW.BESTELLUNG, SHOP.RAW.BESTELLPOSITION

-- ---------------------------------------------------------------
-- Frage
-- Stimmt die Zahl? Wenn nicht: Wo entsteht der Fehler, und welche Zahl
-- gehört in die Antwort?

-- ---------------------------------------------------------------
-- Ergebnis
-- Die ausgefüllte Zeilenbilanz aus Schritt 1, die Erklärung für 159'446 und
-- Ihre Antwort an den Einkauf.


-- ---------------------------------------------------------------
-- Schritt 1 · Zeilenbilanz vorhersagen
-- Bekannt sind:
--   SHOP.RAW.BESTELLUNG       58'110 Zeilen, eine je Bestellung
--   SHOP.RAW.BESTELLPOSITION  84'310 Zeilen, eine je Position
--   8 Bestellungen haben keine Position.
--   141 Positionen haben keine passende Bestellung.
-- Wie viele Zeilen liefert jeder Join? Erst eintragen, dann ausführen.
--   INNER JOIN                               ...
--   LEFT JOIN, Bestellungen links            ...
--   LEFT JOIN, Positionen links              ...
--   FULL OUTER JOIN                          ...
SELECT 'INNER JOIN' AS join_type, COUNT(*) AS row_count
FROM   SHOP.RAW.BESTELLUNG b
JOIN   SHOP.RAW.BESTELLPOSITION p ON p.bestell_id = b.bestell_id
UNION ALL
SELECT 'LEFT JOIN, Bestellungen links', COUNT(*)
FROM   SHOP.RAW.BESTELLUNG b
LEFT JOIN SHOP.RAW.BESTELLPOSITION p ON p.bestell_id = b.bestell_id
UNION ALL
SELECT 'LEFT JOIN, Positionen links', COUNT(*)
FROM   SHOP.RAW.BESTELLPOSITION p
LEFT JOIN SHOP.RAW.BESTELLUNG b ON b.bestell_id = p.bestell_id
UNION ALL
SELECT 'FULL OUTER JOIN', COUNT(*)
FROM   SHOP.RAW.BESTELLUNG b
FULL OUTER JOIN SHOP.RAW.BESTELLPOSITION p ON p.bestell_id = b.bestell_id;


-- ---------------------------------------------------------------
-- Schritt 2 · Dieselbe Spalte, zwei Summen
-- anzahl_artikel steht im Bestellkopf. Notieren Sie vor dem Ausführen,
-- welche der beiden Summen grösser ist und warum.
SELECT (SELECT SUM(anzahl_artikel)
        FROM   SHOP.RAW.BESTELLUNG)                           AS sum_before_join,
       (SELECT SUM(b.anzahl_artikel)
        FROM   SHOP.RAW.BESTELLUNG b
        JOIN   SHOP.RAW.BESTELLPOSITION p ON p.bestell_id = b.bestell_id) AS sum_after_join;


-- ---------------------------------------------------------------
-- Schritt 3 · Woher kommen die 141 Positionen ohne Bestellung?
-- Die Spalte quelldatei nennt die Tagesdatei jeder Zeile.
SELECT p.quelldatei,
       COUNT(*) AS line_count
FROM   SHOP.RAW.BESTELLPOSITION p
WHERE  NOT EXISTS (SELECT 1
                   FROM   SHOP.RAW.BESTELLUNG b
                   WHERE  b.bestell_id = p.bestell_id)
GROUP  BY p.quelldatei
ORDER  BY line_count DESC
LIMIT  5;


-- ---------------------------------------------------------------
-- Schritt 4 · Antwort an den Einkauf
-- Drei Kandidaten: SUM(anzahl_artikel) aus dem Bestellkopf, die Zahl der
-- Positionen, SUM(menge) der Positionen. Welche wählen Sie, und welche
-- Zeilen schliessen Sie dabei aus?
SELECT COUNT(*)   AS line_count,
       SUM(menge) AS quantity
FROM   SHOP.RAW.BESTELLPOSITION;
-- Ihre Antwort: ...
