-- Team A, Sprint 1: Shop-Backend und CRM unverändert laden
-- Format: Lücke im Gerüst | Richtzeit: 40 Minuten | Sozialform: im Team
-- Tipps und Lösung: Lösungen/tag08_datenplattform/sql/10_raw/team-a_shop_crm.md
--
-- Objekte           raw_shop.bestellung, raw_shop.bestellposition, raw_crm.kunde
-- Grain             eine Zeile je Zeile der Lieferdatei
-- Kontrollwert      Zeilen der Dateien in der Landing Zone (Query in Abschnitt 4)
-- Ladeschnitt       1.1.2026, 00.00 Uhr Europe/Zurich
-- Kontext           Rolle TEAM_A, Warehouse WH_TEAM_A
-- Aufgabe           2.1 in sprint-1_raw-layer.md; vier Lücken

USE DATABASE cas_ada;

-- ---------------------------------------------------------------
-- 1  Raw-Tabellen: alle Fachspalten als Text, wie geliefert; dazu die Herkunft.
--    Lücke 1: OR REPLACE oder IF NOT EXISTS? Entscheiden Sie mit Blick auf den
--    zweiten Lauf: COPY INTO merkt sich je Tabelle, welche Dateien geladen sind.
CREATE /* Lücke 1 */ TABLE raw_shop.bestellung (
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
CREATE /* Lücke 1 */ TABLE raw_shop.bestellposition (
  bestell_id VARCHAR, position_nr VARCHAR, artikel_id VARCHAR, menge VARCHAR,
  einzelpreis VARCHAR, status VARCHAR,
  quelldatei VARCHAR, zeilennummer NUMBER, geladen_am TIMESTAMP_LTZ
);
-- Die Quelldatei führt die Spalte alter; hier heisst sie alter_jahre,
-- weil ALTER ein reserviertes Wort ist.
CREATE /* Lücke 1 */ TABLE raw_crm.kunde (
  kunde_id VARCHAR, name VARCHAR, email VARCHAR, alter_jahre VARCHAR, geschlecht VARCHAR,
  ort VARCHAR, plz VARCHAR, region VARCHAR, land VARCHAR, akquisitionskanal VARCHAR,
  segment VARCHAR, erfasst_am VARCHAR,
  quelldatei VARCHAR, zeilennummer NUMBER, geladen_am TIMESTAMP_LTZ
);

-- ---------------------------------------------------------------
-- 2  Laden mit Herkunft je Zeile
--    Lücke 2: ABORT_STATEMENT oder CONTINUE? Was erfährt man bei CONTINUE über
--    eine Zeile, die nicht passt?
COPY INTO raw_shop.bestellung
FROM (SELECT $1, $2, $3, $4, $5, $6,
             METADATA$FILENAME, METADATA$FILE_ROW_NUMBER, METADATA$START_SCAN_TIME
      FROM @plattform.landezone/shop/bestellung/)
FILE_FORMAT = (FORMAT_NAME = 'plattform.ff_csv')
PATTERN = '.*bestellung_2025-.*[.]csv'
ON_ERROR = /* Lücke 2 */;

COPY INTO raw_shop.bestellposition
FROM (SELECT $1, $2, $3, $4, $5, $6,
             METADATA$FILENAME, METADATA$FILE_ROW_NUMBER, METADATA$START_SCAN_TIME
      FROM @plattform.landezone/shop/bestellposition/)
FILE_FORMAT = (FORMAT_NAME = 'plattform.ff_csv')
PATTERN = '.*bestellposition_2025-.*[.]csv'
ON_ERROR = /* Lücke 2 */;

--    Lücke 3: Die drei CRM-Abzüge liegen gepackt in crm/. Wie lautet das
--    Muster? Zuerst nachsehen: LIST @plattform.landezone/crm/;
COPY INTO raw_crm.kunde
FROM (SELECT $1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12,
             METADATA$FILENAME, METADATA$FILE_ROW_NUMBER, METADATA$START_SCAN_TIME
      FROM @plattform.landezone/crm/)
FILE_FORMAT = (FORMAT_NAME = 'plattform.ff_csv')
PATTERN = /* Lücke 3 */
ON_ERROR = /* Lücke 2 */;

-- ---------------------------------------------------------------
-- 3  Fünf Governance-Angaben am geladenen Objekt
--    Lücke 4: classification für die beiden Quellen. Was steht im CRM, was im
--    Shop? Stufen: öffentlich, intern, vertraulich, streng vertraulich.
COMMENT ON TABLE raw_shop.bestellung IS $$
owner:            Team A
classification:   /* Lücke 4 */
source_lineage:   @plattform.landezone/shop/bestellung/ (365 Tagesdateien)
contract_version: 1.0
freshness_slo:    Stand des Vortags, verfügbar ab 02.00
$$;
COMMENT ON TABLE raw_shop.bestellposition IS $$
owner:            Team A
classification:   /* Lücke 4 */
source_lineage:   @plattform.landezone/shop/bestellposition/ (365 Tagesdateien)
contract_version: 1.0
freshness_slo:    Stand des Vortags, verfügbar ab 02.00
$$;
COMMENT ON TABLE raw_crm.kunde IS $$
owner:            Team A
classification:   /* Lücke 4 */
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

-- Frage für Review 1: Dateien in der Landing Zone und Dateien mit Zeilen in der
-- Tabelle. Welche Tagesdatei fehlt in der Tabelle, und ist das ein Ladefehler?
SELECT (SELECT COUNT(*) FROM DIRECTORY(@plattform.landezone)
        WHERE relative_path LIKE 'shop/bestellung/%')               AS files_in_landing_zone,
       (SELECT COUNT(DISTINCT quelldatei) FROM raw_shop.bestellung) AS files_with_rows;

SELECT d.relative_path, d.size
FROM DIRECTORY(@plattform.landezone) d
WHERE d.relative_path LIKE 'shop/bestellung/%'
  AND d.relative_path NOT IN (SELECT DISTINCT quelldatei FROM raw_shop.bestellung);

-- Besonderheiten belegen, nicht bereinigen: Wie viele Preise mit Komma, wie
-- viele Mengen 0, wie viele Dubletten je CRM-Abzug?
SELECT COUNT_IF(einzelpreis LIKE '%,%') AS price_with_comma,
       COUNT_IF(menge = '0')            AS quantity_zero
FROM raw_shop.bestellposition;
SELECT quelldatei, COUNT(*) - COUNT(DISTINCT kunde_id) AS duplicates
FROM raw_crm.kunde
GROUP BY quelldatei
ORDER BY quelldatei;
