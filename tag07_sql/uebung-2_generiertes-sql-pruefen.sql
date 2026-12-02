-- Generiertes SQL prüfen
-- Format: Code lesen und Fehlersuche | Richtzeit: 9 Minuten | Sozialform: zu zweit
-- Tipps und Lösung: Lösungen/tag07_sql/uebung-2_generiertes-sql-pruefen.md

-- ---------------------------------------------------------------
-- Ausgangslage
-- Eine Produktmanagerin hat einen KI-Assistenten gebeten: «Durchschnittlicher
-- Bestellwert je Kundensegment 2025, ohne Stornierungen.» Der Assistent
-- liefert die Query unten. Sie läuft ohne Fehlermeldung, das Segment
-- «privat» erscheint mit 51.09 CHF. Die Zahl soll in eine Präsentation.

-- ---------------------------------------------------------------
-- Daten
-- SHOP.RAW.BESTELLUNG, SHOP.RAW.BESTELLPOSITION, CRM.RAW.KUNDE,
-- ARBEIT.CORE.BESTELLUNG, ARBEIT.CORE.BESTELLPOSITION, ARBEIT.CORE.KUNDE

-- ---------------------------------------------------------------
-- Frage
-- Darf die Zahl in die Präsentation? Welche Stellen der Query sind falsch,
-- und welcher Kontrollwert hätte jeden Fehler gezeigt?

-- ---------------------------------------------------------------
-- Ergebnis
-- Grain des gemittelten Zwischenergebnisses und der gemeinte Grain, je
-- Fehler die Stelle, die Fehlerart und der entlarvende Kontrollwert, dazu
-- der korrigierte Wert für «privat».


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
-- Schritt 1 · Lesen, ohne auszuführen
-- Was ist eine Zeile, über die AVG mittelt? Was müsste sie sein, damit das
-- Ergebnis ein Bestellwert ist?
-- Gemittelt wird über: ...
-- Gemeint ist: ...


-- ---------------------------------------------------------------
-- Schritt 2 · Zeilen zählen
-- Wie viele Zeilen erwarten Sie nach den beiden Joins und dem Filter?
-- Zum Vergleich: Bestellungen, die nicht storniert sind, haben 71'633
-- Positionen (Bestellungen ohne Status eingeschlossen).
-- Ihre Erwartung: ...
SELECT COUNT(*)                     AS row_count,
       COUNT(DISTINCT b.bestell_id) AS order_count
FROM   SHOP.RAW.BESTELLUNG b
JOIN   SHOP.RAW.BESTELLPOSITION p ON p.bestell_id = b.bestell_id
JOIN   CRM.RAW.KUNDE k            ON k.kunde_id = b.kunde_id
WHERE  b.status <> 'storniert';


-- ---------------------------------------------------------------
-- Schritt 3 · Fehler benennen
-- Tragen Sie je gefundene Stelle ein: was falsch ist, welche Fehlerart
-- (syntaktisch, semantisch, logisch, Complication) und welcher Kontrollwert
-- den Fehler zeigt. Erwartet werden mindestens drei Stellen.
--   1 ...
--   2 ...
--   3 ...


-- ---------------------------------------------------------------
-- Schritt 4 · Korrigierte Fassung ergänzen
-- Die Fassung arbeitet auf dem Core Layer. Ergänzen Sie die drei Lücken ???.
-- Grain von order_value: eine Zeile je Bestellung.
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
