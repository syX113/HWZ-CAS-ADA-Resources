-- Lösung: Nie oder nicht
-- Format: Zwei Lösungen vergleichen | Richtzeit: 6 Minuten | Sozialform: zu zweit
-- Aufgabe: tag07_sql/uebung-2_nie-oder-nicht.sql | Tipps und Begründung: Lösungen/tag07_sql/uebung-2_nie-oder-nicht.md

-- ---------------------------------------------------------------
-- Kurzfassung
-- A zählt Kunden mit mindestens einer nicht stornierten Bestellung (38'834),
-- B Kunden ohne jede stornierte Bestellung (35'739). Für die Treueaktion
-- passt B. C liefert 0, weil RETOURE.RAW.RETOURE zwei Zeilen ohne kunde_id hat.


-- ---------------------------------------------------------------
-- Fassung A · erwartet 38'834
SELECT COUNT(DISTINCT kunde_id) AS customer_count
FROM   SHOP.RAW.BESTELLUNG
WHERE  status <> 'storniert';


-- ---------------------------------------------------------------
-- Fassung B · erwartet 35'739
SELECT COUNT(DISTINCT b.kunde_id) AS customer_count
FROM   SHOP.RAW.BESTELLUNG b
WHERE  NOT EXISTS (SELECT 1
                   FROM   SHOP.RAW.BESTELLUNG x
                   WHERE  x.kunde_id = b.kunde_id
                     AND  x.status = 'storniert');


-- ---------------------------------------------------------------
-- Schritt 2 · Mengenvergleich in beide Richtungen
-- erwartet: nur in A 3'108 (Kunden mit stornierten und nicht stornierten
-- Bestellungen), nur in B 13 (Kunden, deren einzige Bestellung keinen Status hat)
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
-- erwartet: 44'020 Kunden mit Bestellung, 8'281 mit Stornierung;
--           8'281 + 35'739 = 44'020
SELECT COUNT(DISTINCT kunde_id) AS customers_with_orders,
       COUNT(DISTINCT CASE WHEN status = 'storniert' THEN kunde_id END) AS customers_with_cancellation
FROM   SHOP.RAW.BESTELLUNG;


-- ---------------------------------------------------------------
-- Schritt 4 · Ursache für die 0
-- erwartet: 8'581 Retouren, 8'579 mit kunde_id, also 2 ohne
SELECT COUNT(*)        AS return_count,
       COUNT(kunde_id) AS with_customer
FROM   RETOURE.RAW.RETOURE;

-- Fassung C mit NOT EXISTS · erwartet 38'321
SELECT COUNT(DISTINCT b.kunde_id) AS customer_count
FROM   SHOP.RAW.BESTELLUNG b
WHERE  NOT EXISTS (SELECT 1
                   FROM   RETOURE.RAW.RETOURE r
                   WHERE  r.kunde_id = b.kunde_id);

-- Gegenprobe: Kunden mit Retoure plus Kunden ohne Retoure
-- erwartet: 5'699 + 38'321 = 44'020
SELECT COUNT(DISTINCT b.kunde_id) AS customers_with_return
FROM   SHOP.RAW.BESTELLUNG b
WHERE  EXISTS (SELECT 1
               FROM   RETOURE.RAW.RETOURE r
               WHERE  r.kunde_id = b.kunde_id);
