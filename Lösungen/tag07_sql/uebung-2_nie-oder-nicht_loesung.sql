-- Lösung: Nie oder nicht
-- Zu zweit, 6 Minuten
-- Aufgabe: tag07_sql/uebung-2_nie-oder-nicht.sql
-- Tipps und Erläuterungen: Lösungen/tag07_sql/uebung-2_nie-oder-nicht.md

-- ---------------------------------------------------------------
-- Kurzfassung
-- A zählt Kunden ohne jede stornierte Bestellung (35'739), B Kunden mit
-- mindestens einer nicht stornierten Bestellung (38'834). Für die
-- Treueaktion passt A. C liefert 0, weil RETOURE.RAW.RETOURE zwei Zeilen
-- ohne kunde_id hat.


-- ---------------------------------------------------------------
-- Fassung A
-- erwartet: 35'739
SELECT COUNT(DISTINCT b.kunde_id) AS customer_count
FROM   SHOP.RAW.BESTELLUNG b
WHERE  NOT EXISTS (SELECT 1
                   FROM   SHOP.RAW.BESTELLUNG x
                   WHERE  x.kunde_id = b.kunde_id
                     AND  x.status = 'storniert');


-- ---------------------------------------------------------------
-- Fassung B
-- erwartet: 38'834
SELECT COUNT(DISTINCT kunde_id) AS customer_count
FROM   SHOP.RAW.BESTELLUNG
WHERE  status <> 'storniert';


-- ---------------------------------------------------------------
-- Schritt 2: Die Kundenmengen in beide Richtungen vergleichen
-- erwartet: nur in A 13 (Kunden, deren Bestellungen alle keinen Status
-- haben), nur in B 3'108 (Kunden mit stornierten und nicht stornierten
-- Bestellungen)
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
-- erwartet: 44'020 Kunden mit Bestellung, 8'281 mit Stornierung;
-- 8'281 plus 35'739 ergibt 44'020
SELECT COUNT(DISTINCT kunde_id) AS customers_with_orders,
       COUNT(DISTINCT CASE WHEN status = 'storniert' THEN kunde_id END) AS customers_with_cancellation
FROM   SHOP.RAW.BESTELLUNG;


-- ---------------------------------------------------------------
-- Schritt 4: Ursache für die 0
-- erwartet: 8'581 Retouren, 8'579 mit kunde_id, also 2 ohne
SELECT COUNT(*)        AS return_count,
       COUNT(kunde_id) AS with_customer
FROM   RETOURE.RAW.RETOURE;

-- Fassung C mit NOT EXISTS
-- erwartet: 38'321
SELECT COUNT(DISTINCT b.kunde_id) AS customer_count
FROM   SHOP.RAW.BESTELLUNG b
WHERE  NOT EXISTS (SELECT 1
                   FROM   RETOURE.RAW.RETOURE r
                   WHERE  r.kunde_id = b.kunde_id);

-- Zweiter Weg: Kunden mit Retoure plus Kunden ohne Retoure
-- erwartet: 5'699 plus 38'321 ergibt 44'020
SELECT COUNT(DISTINCT b.kunde_id) AS customers_with_return
FROM   SHOP.RAW.BESTELLUNG b
WHERE  EXISTS (SELECT 1
               FROM   RETOURE.RAW.RETOURE r
               WHERE  r.kunde_id = b.kunde_id);
