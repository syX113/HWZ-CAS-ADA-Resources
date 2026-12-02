-- Nie oder nicht
-- Zu zweit, 6 Minuten
-- Tipps und Lösung: Lösungen/tag07_sql/uebung-2_nie-oder-nicht.md

-- ---------------------------------------------------------------
-- Ausgangslage
-- Das CRM-Team plant eine Treueaktion für Kunden, die 2025 nie eine
-- Bestellung storniert haben. Die Adressliste muss bis Donnerstag stehen.
-- Zwei Kolleginnen haben gezählt und kommen auf verschiedene Zahlen
-- (Fassung A und B). Für eine zweite Aktion will das CRM-Team zusätzlich
-- wissen, wie viele Kunden nie etwas retourniert haben; diese Query
-- (Fassung C) liefert 0. Die Daten stehen in SHOP.RAW.BESTELLUNG und
-- RETOURE.RAW.RETOURE.

-- ---------------------------------------------------------------
-- Aufgabe
-- Welche Frage beantwortet jede Fassung, und welche Zahl passt zur
-- Treueaktion? Prüfen Sie Ihre Antwort über die Kundenmengen und über eine
-- Summe. Notieren Sie zu A und B die Frage, die sie beantworten, das
-- Ergebnis der Prüfung und die Ursache für die 0 in Fassung C.


-- ---------------------------------------------------------------
-- Fassung A
SELECT COUNT(DISTINCT b.kunde_id) AS customer_count
FROM   SHOP.RAW.BESTELLUNG b
WHERE  NOT EXISTS (SELECT 1
                   FROM   SHOP.RAW.BESTELLUNG x
                   WHERE  x.kunde_id = b.kunde_id
                     AND  x.status = 'storniert');


-- ---------------------------------------------------------------
-- Fassung B
SELECT COUNT(DISTINCT kunde_id) AS customer_count
FROM   SHOP.RAW.BESTELLUNG
WHERE  status <> 'storniert';


-- ---------------------------------------------------------------
-- Fassung C: Kunden mit Bestellung, aber ohne Retoure
SELECT COUNT(DISTINCT b.kunde_id) AS customer_count
FROM   SHOP.RAW.BESTELLUNG b
WHERE  b.kunde_id NOT IN (SELECT r.kunde_id FROM RETOURE.RAW.RETOURE r);


-- ---------------------------------------------------------------
-- Schritt 1: Lesen
-- Formulieren Sie für A und B die Frage, die sie tatsächlich beantworten.
-- A: ...
-- B: ...


-- ---------------------------------------------------------------
-- Schritt 2: Die Kundenmengen vergleichen
-- Vergleichen Sie die Kundenmengen beider Fassungen in beide Richtungen.
-- Wie viele Kunden stehen nur in A, wie viele nur in B? Erklären Sie beide
-- Gruppen mit dem Status ihrer Bestellungen.
SELECT 'nur in A' AS side, COUNT(*) AS customer_count
FROM  (SELECT b.kunde_id FROM SHOP.RAW.BESTELLUNG b
       WHERE  NOT EXISTS (SELECT 1 FROM SHOP.RAW.BESTELLUNG x
                          WHERE x.kunde_id = b.kunde_id AND x.status = 'storniert')
       EXCEPT
       SELECT kunde_id FROM SHOP.RAW.BESTELLUNG WHERE status <> 'storniert')
UNION ALL
SELECT 'nur in B', COUNT(*)
FROM  (SELECT kunde_id FROM SHOP.RAW.BESTELLUNG WHERE status <> 'storniert'
       EXCEPT
       SELECT b.kunde_id FROM SHOP.RAW.BESTELLUNG b
       WHERE  NOT EXISTS (SELECT 1 FROM SHOP.RAW.BESTELLUNG x
                          WHERE x.kunde_id = b.kunde_id AND x.status = 'storniert'));


-- ---------------------------------------------------------------
-- Schritt 3: Die Summe prüfen
-- Kunden mit mindestens einer stornierten Bestellung plus Kunden ohne
-- stornierte Bestellung müssen alle Kunden mit Bestellung ergeben.
-- Ergänzen Sie die fehlende Zahl und prüfen Sie die Gleichung.
SELECT COUNT(DISTINCT kunde_id) AS customers_with_orders,
       COUNT(DISTINCT CASE WHEN status = 'storniert' THEN kunde_id END) AS customers_with_cancellation
FROM   SHOP.RAW.BESTELLUNG;
-- Gleichung: ... + ... = ...


-- ---------------------------------------------------------------
-- Schritt 4: Warum liefert Fassung C 0?
-- Sehen Sie sich die Spalte kunde_id der Retouren an.
SELECT COUNT(*)        AS return_count,
       COUNT(kunde_id) AS with_customer
FROM   RETOURE.RAW.RETOURE;
-- Ursache: ...
-- Schreiben Sie Fassung C mit NOT EXISTS neu und führen Sie sie aus.
