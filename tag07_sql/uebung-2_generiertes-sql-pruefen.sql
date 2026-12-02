-- Generiertes SQL prüfen
-- Zu zweit, 9 Minuten
-- Tipps und Lösung: Lösungen/tag07_sql/uebung-2_generiertes-sql-pruefen.md

-- ---------------------------------------------------------------
-- Ausgangslage
-- Eine Produktmanagerin präsentiert morgen der Geschäftsleitung den
-- durchschnittlichen Bestellwert je Kundensegment 2025, ohne Stornierungen.
-- Die Query unten hat ein KI-Assistent für sie geschrieben. Sie läuft ohne
-- Fehlermeldung, das Segment «privat» erscheint mit 51.09 CHF. Bevor die
-- Zahl auf die Folie kommt, bittet sie Sie um eine Prüfung.
--
-- Die Query liest SHOP.RAW.BESTELLUNG, SHOP.RAW.BESTELLPOSITION und
-- CRM.RAW.KUNDE. Für die Korrektur stehen ARBEIT.CORE.BESTELLUNG,
-- ARBEIT.CORE.BESTELLPOSITION und ARBEIT.CORE.KUNDE bereit.

-- ---------------------------------------------------------------
-- Aufgabe
-- Darf die Zahl in die Präsentation? Bestimmen Sie, über welche Zeilen die
-- Query mittelt und über welche sie mitteln müsste. Notieren Sie zu jedem
-- Fehler die Stelle, die Fehlerart und den Kontrollwert, der ihn zeigt, und
-- ergänzen Sie die korrigierte Fassung. Am Ende steht der richtige Wert für
-- «privat».


-- ---------------------------------------------------------------
-- Die Query des Assistenten
SELECT k.segment,
       ROUND(AVG(p.menge * CAST(REPLACE(p.einzelpreis, ',', '.') AS NUMBER(12,2))), 2) AS avg_order_value
FROM   SHOP.RAW.BESTELLUNG b
JOIN   SHOP.RAW.BESTELLPOSITION p ON p.bestell_id = b.bestell_id
JOIN   CRM.RAW.KUNDE k            ON k.kunde_id = b.kunde_id
WHERE  b.status <> 'storniert'
GROUP  BY k.segment
ORDER  BY k.segment;


-- ---------------------------------------------------------------
-- Schritt 1: Lesen, ohne auszuführen
-- Was ist eine Zeile, über die AVG mittelt? Was müsste eine Zeile sein,
-- damit das Ergebnis ein Bestellwert ist?
-- Gemittelt wird über: ...
-- Gemeint ist: ...


-- ---------------------------------------------------------------
-- Schritt 2: Zeilen zählen
-- Wie viele Zeilen erwarten Sie nach den beiden Joins und dem Filter?
-- Zum Vergleich: 2025 gibt es 49'446 Bestellungen, die nicht storniert
-- sind, mit zusammen 71'633 Positionen. Bestellungen ohne Status sind darin
-- eingeschlossen.
-- Ihre Erwartung: ...
SELECT COUNT(*)                     AS row_count,
       COUNT(DISTINCT b.bestell_id) AS order_count
FROM   SHOP.RAW.BESTELLUNG b
JOIN   SHOP.RAW.BESTELLPOSITION p ON p.bestell_id = b.bestell_id
JOIN   CRM.RAW.KUNDE k            ON k.kunde_id = b.kunde_id
WHERE  b.status <> 'storniert';


-- ---------------------------------------------------------------
-- Schritt 3: Fehler benennen
-- Die Query hat vier fehlerhafte Stellen. Tragen Sie zu jeder ein, was
-- falsch ist, welche Fehlerart vorliegt (syntaktisch, semantisch, logisch
-- oder Complication) und welcher Kontrollwert den Fehler zeigt.
--   1 ...
--   2 ...
--   3 ...
--   4 ...


-- ---------------------------------------------------------------
-- Schritt 4: Korrigierte Fassung ergänzen
-- Die Fassung arbeitet auf dem Core Layer. Ergänzen Sie die drei Lücken ???.
-- Die CTE order_value hat eine Zeile je Bestellung.
WITH order_value AS (
    SELECT b.bestell_id,
           b.kunde_id,
           SUM(p.umsatz) AS order_value
    FROM   ARBEIT.CORE.BESTELLUNG b
    JOIN   ARBEIT.CORE.BESTELLPOSITION p ON p.bestell_id = b.bestell_id
    WHERE  ???
    GROUP  BY b.bestell_id, b.kunde_id
)
SELECT COALESCE(k.segment, 'ohne Stammsatz') AS customer_segment,
       COUNT(*)                              AS order_count,
       ROUND(AVG(o.order_value), 2)          AS avg_order_value
FROM   order_value o
??? ARBEIT.CORE.KUNDE k ON k.kunde_id = o.kunde_id   -- eine Zeile je Kunde, Stand 15.11.2025
GROUP  BY ???
ORDER  BY customer_segment;
