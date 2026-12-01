--  90_abnahme.sql
--  Prueft den geladenen Bestand gegen die Kontrollwerte aus KONTROLLWERTE.md.
--
--  Das Skript liefert eine Ergebnismenge mit drei Spalten: pruefung, erwartet
--  und gemessen. Der Orchestrator vergleicht die beiden letzten Spalten und
--  bricht bei jeder Abweichung ab. Damit meldet die Action je Instanz, ob der
--  Datenstand vollstaendig und unveraendert angekommen ist.
--
--  Platzhalter:
--    ${WAREHOUSE}   Name des Compute Warehouse

USE ROLE ACCOUNTADMIN;
USE WAREHOUSE ${WAREHOUSE};

WITH
--  Positionen mit gueltiger, nicht stornierter Bestellung. Das Komma als
--  Dezimalzeichen wird ersetzt, wie es die Kernschicht tun muss.
gueltige_position AS (
  SELECT p.menge * TO_DECIMAL(REPLACE(p.einzelpreis, ',', '.'), 12, 2) AS wert
  FROM SHOP.RAW.BESTELLPOSITION p
  JOIN SHOP.RAW.BESTELLUNG b ON b.bestell_id = p.bestell_id
  WHERE b.status <> 'storniert' OR b.status IS NULL
),
--  Ereignisse nach Deduplizierung und vor dem Ladeschnitt.
ereignis AS (
  SELECT satz:event_id::VARCHAR       AS event_id,
         satz:zeitpunkt_utc::VARCHAR  AS zeitpunkt_utc
  FROM WEB.RAW.EVENT
)
SELECT * FROM (
  --  Zeilenzahlen der Rohschicht --------------------------------------------
  SELECT 'Zeilen SHOP.RAW.BESTELLUNG'        AS pruefung, '58110'   AS erwartet,
         TO_VARCHAR(COUNT(*))                AS gemessen FROM SHOP.RAW.BESTELLUNG
  UNION ALL SELECT 'Zeilen SHOP.RAW.BESTELLPOSITION', '84310',
         TO_VARCHAR(COUNT(*)) FROM SHOP.RAW.BESTELLPOSITION
  UNION ALL SELECT 'Zeilen CRM.RAW.KUNDE', '262878',
         TO_VARCHAR(COUNT(*)) FROM CRM.RAW.KUNDE
  UNION ALL SELECT 'Zeilen PIM.RAW.ARTIKEL', '29120',
         TO_VARCHAR(COUNT(*)) FROM PIM.RAW.ARTIKEL
  UNION ALL SELECT 'Zeilen PIM.RAW.PREISHISTORIE', '49429',
         TO_VARCHAR(COUNT(*)) FROM PIM.RAW.PREISHISTORIE
  UNION ALL SELECT 'Zeilen LAGER.RAW.BESTAND', '1782501',
         TO_VARCHAR(COUNT(*)) FROM LAGER.RAW.BESTAND
  UNION ALL SELECT 'Zeilen RETOURE.RAW.RETOURE', '8581',
         TO_VARCHAR(COUNT(*)) FROM RETOURE.RAW.RETOURE
  UNION ALL SELECT 'Zeilen ALTSYSTEM.RAW.RECHNUNGSZEILE', '516384',
         TO_VARCHAR(COUNT(*)) FROM ALTSYSTEM.RAW.RECHNUNGSZEILE
  UNION ALL SELECT 'Zeilen ALTSYSTEM.RAW.ARTIKELCODE', '3955',
         TO_VARCHAR(COUNT(*)) FROM ALTSYSTEM.RAW.ARTIKELCODE
  UNION ALL SELECT 'Zeilen WEB.RAW.EVENT', '830157',
         TO_VARCHAR(COUNT(*)) FROM WEB.RAW.EVENT
  UNION ALL SELECT 'Zeilen REFERENZ.RAW.LAGER', '10',
         TO_VARCHAR(COUNT(*)) FROM REFERENZ.RAW.LAGER
  UNION ALL SELECT 'Zeilen REFERENZ.RAW.KANAL', '7',
         TO_VARCHAR(COUNT(*)) FROM REFERENZ.RAW.KANAL
  UNION ALL SELECT 'Zeilen REFERENZ.RAW.RETOURENGRUND', '6',
         TO_VARCHAR(COUNT(*)) FROM REFERENZ.RAW.RETOURENGRUND
  UNION ALL SELECT 'Zeilen REFERENZ.RAW.FEIERTAG', '46',
         TO_VARCHAR(COUNT(*)) FROM REFERENZ.RAW.FEIERTAG
  UNION ALL SELECT 'Zeilen REFERENZ.RAW.WECHSELKURS', '1',
         TO_VARCHAR(COUNT(*)) FROM REFERENZ.RAW.WECHSELKURS

  --  Herkunft der Zeilen ----------------------------------------------------
  UNION ALL SELECT 'Tagesdateien in SHOP.RAW.BESTELLUNG', '364',
         TO_VARCHAR(COUNT(DISTINCT quelldatei)) FROM SHOP.RAW.BESTELLUNG
  UNION ALL SELECT 'Vollabzuege in CRM.RAW.KUNDE', '3',
         TO_VARCHAR(COUNT(DISTINCT quelldatei)) FROM CRM.RAW.KUNDE
  UNION ALL SELECT 'Monatsdateien in LAGER.RAW.BESTAND', '12',
         TO_VARCHAR(COUNT(DISTINCT quelldatei)) FROM LAGER.RAW.BESTAND
  UNION ALL SELECT 'Lieferdateien in WEB.RAW.EVENT', '76',
         TO_VARCHAR(COUNT(DISTINCT quelldatei)) FROM WEB.RAW.EVENT

  --  Inhaltliche Kontrollwerte ----------------------------------------------
  UNION ALL SELECT 'Bestellungen storniert', '8657',
         TO_VARCHAR(COUNT(*)) FROM SHOP.RAW.BESTELLUNG WHERE status = 'storniert'
  UNION ALL SELECT 'Bestellungen ohne Status', '25',
         TO_VARCHAR(COUNT(*)) FROM SHOP.RAW.BESTELLUNG WHERE status IS NULL
  UNION ALL SELECT 'Positionen mit Komma als Dezimalzeichen', '12',
         TO_VARCHAR(COUNT(*)) FROM SHOP.RAW.BESTELLPOSITION
         WHERE einzelpreis LIKE '%,%'
  UNION ALL SELECT 'Positionen ohne gueltige Bestellung', '141',
         TO_VARCHAR(COUNT(*)) FROM SHOP.RAW.BESTELLPOSITION p
         WHERE NOT EXISTS (SELECT 1 FROM SHOP.RAW.BESTELLUNG b
                           WHERE b.bestell_id = p.bestell_id)
  UNION ALL SELECT 'Kunden eindeutig', '94043',
         TO_VARCHAR(COUNT(DISTINCT kunde_id)) FROM CRM.RAW.KUNDE
  UNION ALL SELECT 'Artikel ohne Kategorie', '60',
         TO_VARCHAR(COUNT(*)) FROM PIM.RAW.ARTIKEL WHERE kategorie IS NULL
  UNION ALL SELECT 'Artikel im Kernsortiment', '4993',
         TO_VARCHAR(COUNT(DISTINCT artikel_id)) FROM LAGER.RAW.BESTAND
  UNION ALL SELECT 'Tage mit Bestandsdaten', '357',
         TO_VARCHAR(COUNT(DISTINCT datum)) FROM LAGER.RAW.BESTAND
  UNION ALL SELECT 'Retouren ohne gueltige Bestellung', '53',
         TO_VARCHAR(COUNT(*)) FROM RETOURE.RAW.RETOURE r
         WHERE NOT EXISTS (SELECT 1 FROM SHOP.RAW.BESTELLUNG b
                           WHERE b.bestell_id = r.bestell_id)
  UNION ALL SELECT 'Altsystem Stornozeilen', '8928',
         TO_VARCHAR(COUNT(*)) FROM ALTSYSTEM.RAW.RECHNUNGSZEILE
         WHERE invoice LIKE 'C%'
  UNION ALL SELECT 'Altsystem Zeilen ohne Kundennummer', '127216',
         TO_VARCHAR(COUNT(*)) FROM ALTSYSTEM.RAW.RECHNUNGSZEILE
         WHERE customerid IS NULL

  --  Summen -----------------------------------------------------------------
  UNION ALL SELECT 'Umsatz ohne Stornierungen', '4299423.38',
         TO_VARCHAR(SUM(wert)) FROM gueltige_position
  UNION ALL SELECT 'Retourwert', '523656.97',
         TO_VARCHAR(SUM(retourwert)) FROM RETOURE.RAW.RETOURE
  UNION ALL SELECT 'Altsystem Umsatz GBP ohne Storno', '10005767.74',
         TO_VARCHAR(SUM(quantity * price))
         FROM ALTSYSTEM.RAW.RECHNUNGSZEILE WHERE invoice NOT LIKE 'C%'
  UNION ALL SELECT 'Bestand am 31.12.2025', '79024',
         TO_VARCHAR(SUM(bestand)) FROM LAGER.RAW.BESTAND
         WHERE datum = '2025-12-31'

  --  Ereignisstrom ----------------------------------------------------------
  UNION ALL SELECT 'Ereignisse eindeutig', '828657',
         TO_VARCHAR(COUNT(DISTINCT event_id)) FROM ereignis
  UNION ALL SELECT 'Ereignisse im Geschaeftsjahr', '828407',
         TO_VARCHAR(COUNT(DISTINCT event_id)) FROM ereignis
         WHERE zeitpunkt_utc < '2026-01-01'

  --  Kodierung --------------------------------------------------------------
  --  Wird die Latin-1-Datei mit dem falschen Dateiformat geladen, steht hier
  --  ein beschaedigtes Zeichen statt des Umlauts.
  UNION ALL SELECT 'Latin-1 korrekt dekodiert', 'Größe passt nicht',
         MAX(bezeichnung) FROM REFERENZ.RAW.RETOURENGRUND WHERE grund_id = 'G1'
  UNION ALL SELECT 'Feiertage Schweiz landesweit', '4',
         TO_VARCHAR(COUNT(*)) FROM REFERENZ.RAW.FEIERTAG
         WHERE land = 'CH' AND satz:global::BOOLEAN = TRUE
  UNION ALL SELECT 'Kurstage im Wechselkurs', '256',
         TO_VARCHAR(COUNT(*)) FROM REFERENZ.RAW.WECHSELKURS,
         LATERAL FLATTEN(input => satz:rates)
) ORDER BY pruefung;
