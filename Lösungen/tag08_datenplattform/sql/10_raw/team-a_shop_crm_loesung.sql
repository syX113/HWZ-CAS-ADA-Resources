-- Lösung: Team A, Sprint 1: Shop-Backend und CRM unverändert laden
-- Format: Lücke im Gerüst | Richtzeit: 40 Minuten | Sozialform: im Team
-- Aufgabe: tag08_datenplattform/sql/10_raw/team-a_shop_crm.sql | Tipps und Begründung: Lösungen/tag08_datenplattform/sql/10_raw/team-a_shop_crm.md
--
-- Objekte           raw_shop.bestellung, raw_shop.bestellposition, raw_crm.kunde
-- Grain             eine Zeile je Zeile der Lieferdatei
-- Kontrollwert      58'110 (364 von 365 Tagesdateien mit Zeilen), 84'310,
--                   262'878 (81'232 + 87'564 + 94'082)
-- Ladeschnitt       1.1.2026, 00.00 Uhr Europe/Zurich
-- Kontext           Rolle TEAM_A, Warehouse WH_TEAM_A

USE DATABASE cas_ada;

-- ---------------------------------------------------------------
-- 1  Raw-Tabellen: alle Fachspalten als Text, wie geliefert; dazu die Herkunft.
--    IF NOT EXISTS statt OR REPLACE: Die Tabelle behält ihre Load-Metadaten,
--    ein zweiter Lauf lädt keine Datei doppelt.
CREATE TABLE IF NOT EXISTS raw_shop.bestellung (
  bestell_id      VARCHAR,
  kunde_id        VARCHAR,
  bestelldatum    VARCHAR,          -- lokale Zeit Europe/Zurich, Text
  status          VARCHAR,
  kanal           VARCHAR,
  anzahl_artikel  VARCHAR,
  quelldatei      VARCHAR,          -- Pfad in der Landing Zone
  zeilennummer    NUMBER,           -- Zeile in der Datei
  geladen_am      TIMESTAMP_LTZ     -- Beginn des Ladelaufs
);
CREATE TABLE IF NOT EXISTS raw_shop.bestellposition (
  bestell_id VARCHAR, position_nr VARCHAR, artikel_id VARCHAR, menge VARCHAR,
  einzelpreis VARCHAR, status VARCHAR,
  quelldatei VARCHAR, zeilennummer NUMBER, geladen_am TIMESTAMP_LTZ
);
-- Die Quelldatei führt die Spalte alter; hier heisst sie alter_jahre,
-- weil ALTER ein reserviertes Wort ist.
CREATE TABLE IF NOT EXISTS raw_crm.kunde (
  kunde_id VARCHAR, name VARCHAR, email VARCHAR, alter_jahre VARCHAR, geschlecht VARCHAR,
  ort VARCHAR, plz VARCHAR, region VARCHAR, land VARCHAR, akquisitionskanal VARCHAR,
  segment VARCHAR, erfasst_am VARCHAR,
  quelldatei VARCHAR, zeilennummer NUMBER, geladen_am TIMESTAMP_LTZ
);

-- ---------------------------------------------------------------
-- 2  Laden mit Herkunft je Zeile. CURRENT_TIMESTAMP ist in COPY nicht erlaubt;
--    METADATA$START_SCAN_TIME liefert den Zeitpunkt des Ladelaufs.
COPY INTO raw_shop.bestellung
FROM (SELECT $1, $2, $3, $4, $5, $6,
             METADATA$FILENAME, METADATA$FILE_ROW_NUMBER, METADATA$START_SCAN_TIME
      FROM @plattform.landezone/shop/bestellung/)
FILE_FORMAT = (FORMAT_NAME = 'plattform.ff_csv')
PATTERN = '.*bestellung_2025-.*[.]csv'
ON_ERROR = ABORT_STATEMENT;

COPY INTO raw_shop.bestellposition
FROM (SELECT $1, $2, $3, $4, $5, $6,
             METADATA$FILENAME, METADATA$FILE_ROW_NUMBER, METADATA$START_SCAN_TIME
      FROM @plattform.landezone/shop/bestellposition/)
FILE_FORMAT = (FORMAT_NAME = 'plattform.ff_csv')
PATTERN = '.*bestellposition_2025-.*[.]csv'
ON_ERROR = ABORT_STATEMENT;

COPY INTO raw_crm.kunde
FROM (SELECT $1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12,
             METADATA$FILENAME, METADATA$FILE_ROW_NUMBER, METADATA$START_SCAN_TIME
      FROM @plattform.landezone/crm/)
FILE_FORMAT = (FORMAT_NAME = 'plattform.ff_csv')
PATTERN = '.*kunde_2025-.*[.]csv[.]gz'
ON_ERROR = ABORT_STATEMENT;

-- ---------------------------------------------------------------
-- 3  Fünf Governance-Angaben am geladenen Objekt
COMMENT ON TABLE raw_shop.bestellung IS $$
owner:            Team A
classification:   vertraulich
source_lineage:   @plattform.landezone/shop/bestellung/ (365 Tagesdateien)
contract_version: 1.0
freshness_slo:    Stand des Vortags, verfügbar ab 02.00
$$;
COMMENT ON TABLE raw_shop.bestellposition IS $$
owner:            Team A
classification:   intern
source_lineage:   @plattform.landezone/shop/bestellposition/ (365 Tagesdateien)
contract_version: 1.0
freshness_slo:    Stand des Vortags, verfügbar ab 02.00
$$;
COMMENT ON TABLE raw_crm.kunde IS $$
owner:            Team A
classification:   vertraulich
source_lineage:   @plattform.landezone/crm/ (Vollabzüge 15.3., 15.7., 15.11.2025)
contract_version: 1.0
freshness_slo:    Vollabzug dreimal jährlich, verfügbar am Folgetag
$$;

-- ---------------------------------------------------------------
-- 4  Vollständigkeit: Zeilen der Quelle gegen Zeilen der Tabelle.
--    Die Query auf die Stage zählt die Zeilen der Dateien, ohne zu laden.
SELECT 'bestellung' AS object_name,
       (SELECT COUNT(*) FROM @plattform.landezone/shop/bestellung/ (FILE_FORMAT => 'plattform.ff_csv')) AS source_rows,
       (SELECT COUNT(*) FROM raw_shop.bestellung)                                                    AS table_rows
UNION ALL
SELECT 'bestellposition',
       (SELECT COUNT(*) FROM @plattform.landezone/shop/bestellposition/ (FILE_FORMAT => 'plattform.ff_csv')),
       (SELECT COUNT(*) FROM raw_shop.bestellposition)
UNION ALL
SELECT 'kunde',
       (SELECT COUNT(*) FROM @plattform.landezone/crm/ (FILE_FORMAT => 'plattform.ff_csv')),
       (SELECT COUNT(*) FROM raw_crm.kunde);
-- erwartet: 58'110 / 58'110, 84'310 / 84'310, 262'878 / 262'878

-- Dateien in der Landing Zone und Dateien mit Zeilen in der Tabelle: 365 und 364
SELECT (SELECT COUNT(*) FROM DIRECTORY(@plattform.landezone)
        WHERE relative_path LIKE 'shop/bestellung/%')          AS files_in_landing_zone,
       (SELECT COUNT(DISTINCT quelldatei) FROM raw_shop.bestellung) AS files_with_rows;

-- die fehlende Datei: Tagesdatei ohne Zeilen in der Tabelle
SELECT d.relative_path, d.size
FROM DIRECTORY(@plattform.landezone) d
WHERE d.relative_path LIKE 'shop/bestellung/%'
  AND d.relative_path NOT IN (SELECT DISTINCT quelldatei FROM raw_shop.bestellung);
-- erwartet: shop/bestellung/bestellung_2025-02-12.csv, 0 Byte

-- Besonderheiten belegen, nicht bereinigen
SELECT COUNT_IF(einzelpreis LIKE '%,%') AS price_with_comma,      -- 12
       COUNT_IF(menge = '0')            AS quantity_zero          -- 6
FROM raw_shop.bestellposition;
SELECT quelldatei, COUNT(*) - COUNT(DISTINCT kunde_id) AS duplicates   -- 37, 38, 39
FROM raw_crm.kunde
GROUP BY quelldatei
ORDER BY quelldatei;
