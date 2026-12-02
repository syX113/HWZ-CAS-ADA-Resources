-- Nie oder nicht
-- Format: Zwei Lösungen vergleichen | Richtzeit: 6 Minuten | Sozialform: zu zweit
-- Tipps und Lösung: Lösungen/tag07_sql/uebung-2_nie-oder-nicht.md

-- ---------------------------------------------------------------
-- Ausgangslage
-- Das CRM-Team plant eine Treueaktion für Kunden, die 2025 nie eine
-- Bestellung storniert haben. Zwei Kollegen liefern unterschiedliche Zahlen.
-- Eine dritte Query soll zusätzlich die Kunden ohne Retoure zählen und
-- liefert 0.

-- ---------------------------------------------------------------
-- Daten
-- SHOP.RAW.BESTELLUNG, RETOURE.RAW.RETOURE

-- ---------------------------------------------------------------
-- Frage
-- Welche Frage beantwortet jede Query? Wie belegen Sie mit einer
-- Gegenprobe, welche Zahl zur Treueaktion passt?

-- ---------------------------------------------------------------
-- Ergebnis
-- Je Query die Frage in einem Satz, die Gegenprobe mit ihrem Ergebnis,
-- die Ursache für die 0.


-- ---------------------------------------------------------------
-- Fassung A
SELECT COUNT(DISTINCT kunde_id) AS customer_count
FROM   SHOP.RAW.BESTELLUNG
WHERE  status <> 'storniert';


-- ---------------------------------------------------------------
-- Fassung B
SELECT COUNT(DISTINCT b.kunde_id) AS customer_count
FROM   SHOP.RAW.BESTELLUNG b
WHERE  NOT EXISTS (SELECT 1
                   FROM   SHOP.RAW.BESTELLUNG x
                   WHERE  x.kunde_id = b.kunde_id
                     AND  x.status = 'storniert');


-- ---------------------------------------------------------------
-- Fassung C: Kunden mit Bestellung, aber ohne Retoure
SELECT COUNT(DISTINCT b.kunde_id) AS customer_count
FROM   SHOP.RAW.BESTELLUNG b
WHERE  b.kunde_id NOT IN (SELECT r.kunde_id FROM RETOURE.RAW.RETOURE r);


-- ---------------------------------------------------------------
-- Schritt 1 · Lesen
-- Formulieren Sie für A und B die Frage, die sie wirklich beantworten.
-- A: ...
-- B: ...


-- ---------------------------------------------------------------
-- Schritt 2 · Gegenprobe über die Mengen
-- Vergleichen Sie die Kundenmengen beider Fassungen in beide Richtungen.
-- Wie viele Kunden stehen nur in A, wie viele nur in B? Erklären Sie beide
-- Gruppen mit dem Status ihrer Bestellungen.
SELECT 'nur in A' AS side, COUNT(*) AS customer_count
FROM  (SELECT kunde_id FROM SHOP.RAW.BESTELLUNG WHERE status <> 'storniert'
       EXCEPT
       SELECT b.kunde_id FROM SHOP.RAW.BESTELLUNG b
       WHERE  NOT EXISTS (SELECT 1 FROM SHOP.RAW.BESTELLUNG x
                          WHERE x.kunde_id = b.kunde_id AND x.status = 'storniert'))
UNION ALL
SELECT 'nur in B', COUNT(*)
FROM  (SELECT b.kunde_id FROM SHOP.RAW.BESTELLUNG b
       WHERE  NOT EXISTS (SELECT 1 FROM SHOP.RAW.BESTELLUNG x
                          WHERE x.kunde_id = b.kunde_id AND x.status = 'storniert')
       EXCEPT
       SELECT kunde_id FROM SHOP.RAW.BESTELLUNG WHERE status <> 'storniert');


-- ---------------------------------------------------------------
-- Schritt 3 · Gegenprobe über die Summe
-- Kunden mit mindestens einer stornierten Bestellung plus Kunden ohne
-- stornierte Bestellung müssen alle Kunden mit Bestellung ergeben.
-- Ergänzen Sie die fehlende Zahl und prüfen Sie die Gleichung.
SELECT COUNT(DISTINCT kunde_id) AS customers_with_orders,
       COUNT(DISTINCT CASE WHEN status = 'storniert' THEN kunde_id END) AS customers_with_cancellation
FROM   SHOP.RAW.BESTELLUNG;
-- Gleichung: ... + ... = ...


-- ---------------------------------------------------------------
-- Schritt 4 · Warum liefert Fassung C 0?
-- Sehen Sie sich die Spalte kunde_id der Retouren an.
SELECT COUNT(*)        AS return_count,
       COUNT(kunde_id) AS with_customer
FROM   RETOURE.RAW.RETOURE;
-- Ursache: ...
-- Schreiben Sie Fassung C mit NOT EXISTS neu und führen Sie sie aus.
