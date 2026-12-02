-- Team D, Sprint 1: Retourenportal unverändert laden
-- Format: Lücke im Gerüst | Richtzeit: 40 Minuten | Sozialform: im Team
-- Tipps und Lösung: Lösungen/tag08_datenplattform/sql/10_raw/team-d_retoure.md
--
-- Objekte           raw_retoure.retoure, raw_retoure.retourengrund
-- Grain             eine Zeile je Zeile der Lieferdatei
-- Kontrollwert      Zeilen der Lieferdateien; sechs Retourengründe
-- Ladeschnitt       1.1.2026, 00.00 Uhr Europe/Zurich
-- Kontext           Rolle TEAM_D, Warehouse WH_TEAM_D
-- Aufgabe           2.1 und 2.3 in sprint-1_raw-layer.md; drei Lücken

USE DATABASE cas_ada;

CREATE TABLE IF NOT EXISTS raw_retoure.retoure (
  retoure_id VARCHAR, bestell_id VARCHAR, kunde_id VARCHAR, artikel_id VARCHAR, menge VARCHAR,
  grund_id VARCHAR, lager_id VARCHAR, retourdatum VARCHAR, retourwert VARCHAR,
  quelldatei VARCHAR, zeilennummer NUMBER, geladen_am TIMESTAMP_LTZ
);
CREATE TABLE IF NOT EXISTS raw_retoure.retourengrund (
  grund_id VARCHAR, bezeichnung VARCHAR, obergruppe VARCHAR,
  quelldatei VARCHAR, zeilennummer NUMBER, geladen_am TIMESTAMP_LTZ
);

COPY INTO raw_retoure.retoure
FROM (SELECT $1, $2, $3, $4, $5, $6, $7, $8, $9,
             METADATA$FILENAME, METADATA$FILE_ROW_NUMBER, METADATA$START_SCAN_TIME
      FROM @plattform.landezone/retoure/retoure.csv)
FILE_FORMAT = (FORMAT_NAME = 'plattform.ff_csv')
ON_ERROR = ABORT_STATEMENT;

-- ---------------------------------------------------------------
-- Lücke 1: Mit plattform.ff_csv bricht dieser Befehl ab (Aufgabe 2.3).
--          Welches File Format ist richtig? Vor dem Laden ansehen:
--          SELECT $1, $2 FROM @plattform.landezone/referenz/retourengrund.csv
--                 (FILE_FORMAT => 'plattform.ff_csv_latin1');
COPY INTO raw_retoure.retourengrund
FROM (SELECT $1, $2, $3,
             METADATA$FILENAME, METADATA$FILE_ROW_NUMBER, METADATA$START_SCAN_TIME
      FROM @plattform.landezone/referenz/retourengrund.csv)
FILE_FORMAT = (FORMAT_NAME = /* Lücke 1 */)
ON_ERROR = ABORT_STATEMENT;

-- ---------------------------------------------------------------
-- Lücke 2: classification der Retouren. Welche Spalte macht aus einer
--          Retoure eine Angabe über eine Person?
COMMENT ON TABLE raw_retoure.retoure IS $$
owner:            Team D
classification:   /* Lücke 2 */
source_lineage:   @plattform.landezone/retoure/retoure.csv
contract_version: 1.0
freshness_slo:    Stand des Vortags, verfügbar ab 02.00
$$;
COMMENT ON TABLE raw_retoure.retourengrund IS $$
owner:            Team D
classification:   intern
source_lineage:   @plattform.landezone/referenz/retourengrund.csv (Latin-1)
contract_version: 1.0
freshness_slo:    bei Änderung, verfügbar am Folgetag
$$;

-- ---------------------------------------------------------------
-- Kontrolle: Zeilen gegen die Stage
SELECT (SELECT COUNT(*) FROM @plattform.landezone/retoure/retoure.csv (FILE_FORMAT => 'plattform.ff_csv')) AS source_rows,
       (SELECT COUNT(*) FROM raw_retoure.retoure)                                                          AS table_rows,
       (SELECT COUNT(*) FROM raw_retoure.retourengrund)                                                    AS reasons;
SELECT grund_id, bezeichnung FROM raw_retoure.retourengrund ORDER BY grund_id;

-- ---------------------------------------------------------------
-- Lücke 3: Befund für Review 1. Wie viele Retouren verweisen auf eine
-- Bestellung, die es im Shop nicht gibt? Die Bestellungen lädt Team A nach
-- raw_shop.bestellung.
SELECT COUNT(*) AS returns_without_order
FROM raw_retoure.retoure r
WHERE /* Lücke 3 */;
