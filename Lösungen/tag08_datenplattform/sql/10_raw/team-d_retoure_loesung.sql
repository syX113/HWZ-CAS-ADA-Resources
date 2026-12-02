-- Lösung: Team D, Sprint 1: Retourenportal unverändert laden
-- Format: Lücke im Gerüst | Richtzeit: 40 Minuten | Sozialform: im Team
-- Aufgabe: tag08_datenplattform/sql/10_raw/team-d_retoure.sql | Tipps und Begründung: Lösungen/tag08_datenplattform/sql/10_raw/team-d_retoure.md
--
-- Objekte           raw_retoure.retoure, raw_retoure.retourengrund
-- Grain             eine Zeile je Zeile der Lieferdatei
-- Kontrollwert      8'581 Retouren, 6 Gründe
-- Ladeschnitt       1.1.2026, 00.00 Uhr Europe/Zurich
-- Kontext           Rolle TEAM_D, Warehouse WH_TEAM_D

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
-- Die Codeliste ist Latin-1 kodiert. Mit ff_csv (UTF8) bricht COPY ab:
-- «Invalid UTF8 detected in string», weil REPLACE_INVALID_CHARACTERS
-- standardmässig FALSE ist. Der Abbruch ist erwünscht; die Lösung ist das
-- passende File Format, nicht das Ersetzen der Zeichen.
COPY INTO raw_retoure.retourengrund
FROM (SELECT $1, $2, $3,
             METADATA$FILENAME, METADATA$FILE_ROW_NUMBER, METADATA$START_SCAN_TIME
      FROM @plattform.landezone/referenz/retourengrund.csv)
FILE_FORMAT = (FORMAT_NAME = 'plattform.ff_csv_latin1')
ON_ERROR = ABORT_STATEMENT;

COMMENT ON TABLE raw_retoure.retoure IS $$
owner:            Team D
classification:   vertraulich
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
-- Kontrolle: Zeilen gegen die Stage, 8'581 auf beiden Seiten
SELECT (SELECT COUNT(*) FROM @plattform.landezone/retoure/retoure.csv (FILE_FORMAT => 'plattform.ff_csv')) AS source_rows,
       (SELECT COUNT(*) FROM raw_retoure.retoure)                                                          AS table_rows,
       (SELECT COUNT(*) FROM raw_retoure.retourengrund)                                                    AS reasons;  -- 6
SELECT grund_id, bezeichnung FROM raw_retoure.retourengrund ORDER BY grund_id;
-- G1 zeigt Umlaut und Eszett korrekt, nicht «GrÃ¶» und nicht «Gr?sse»

-- ---------------------------------------------------------------
-- Befund für Review 1: Retouren ohne gültigen Bestellbezug
SELECT COUNT(*) AS returns_without_order                         -- 53
FROM raw_retoure.retoure r
WHERE NOT EXISTS (SELECT 1 FROM raw_shop.bestellung b WHERE b.bestell_id = r.bestell_id);
