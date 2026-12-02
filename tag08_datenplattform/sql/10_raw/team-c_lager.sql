-- Team C, Sprint 1: Lagerverwaltung unverändert laden
-- Format: Lücke im Gerüst | Richtzeit: 40 Minuten | Sozialform: im Team
-- Tipps und Lösung: Lösungen/tag08_datenplattform/sql/10_raw/team-c_lager.md
--
-- Objekte           raw_lager.bestand, raw_lager.lager
-- Grain             eine Zeile je Zeile der Lieferdatei
-- Kontrollwert      Zeilen der zwölf Monatsdateien; zehn Verteilzentren
-- Ladeschnitt       1.1.2026, 00.00 Uhr Europe/Zurich
-- Kontext           Rolle TEAM_C, Warehouse WH_TEAM_C
-- Aufgabe           2.1 in sprint-1_raw-layer.md; drei Lücken

USE DATABASE cas_ada;

CREATE TABLE IF NOT EXISTS raw_lager.bestand (
  datum VARCHAR, artikel_id VARCHAR, lager_id VARCHAR, bestand VARCHAR,
  quelldatei VARCHAR, zeilennummer NUMBER, geladen_am TIMESTAMP_LTZ
);
CREATE TABLE IF NOT EXISTS raw_lager.lager (
  lager_id VARCHAR, bezeichnung VARCHAR, breitengrad VARCHAR, laengengrad VARCHAR,
  quelldatei VARCHAR, zeilennummer NUMBER, geladen_am TIMESTAMP_LTZ
);

-- ---------------------------------------------------------------
-- Lücke 1: Muster für die zwölf Monatsdateien. Zuerst nachsehen:
--          LIST @plattform.landezone/lager/;
--          Die Dateien sind gepackt; muss das File Format das wissen?
COPY INTO raw_lager.bestand
FROM (SELECT $1, $2, $3, $4,
             METADATA$FILENAME, METADATA$FILE_ROW_NUMBER, METADATA$START_SCAN_TIME
      FROM @plattform.landezone/lager/)
FILE_FORMAT = (FORMAT_NAME = 'plattform.ff_csv')
PATTERN = /* Lücke 1 */
ON_ERROR = ABORT_STATEMENT;

-- ---------------------------------------------------------------
-- Stammliste der Verteilzentren aus den Referenzdaten
COPY INTO raw_lager.lager
FROM (SELECT $1, $2, $3, $4,
             METADATA$FILENAME, METADATA$FILE_ROW_NUMBER, METADATA$START_SCAN_TIME
      FROM @plattform.landezone/referenz/lager.csv)
FILE_FORMAT = (FORMAT_NAME = 'plattform.ff_csv')
ON_ERROR = ABORT_STATEMENT;

-- ---------------------------------------------------------------
-- Lücke 2: freshness_slo. Die Lagerverwaltung schreibt den Tagesstand des
--          Vortags um 03.00 Uhr in die Landing Zone. Was sagen Sie den Teams zu?
COMMENT ON TABLE raw_lager.bestand IS $$
owner:            Team C
classification:   intern
source_lineage:   @plattform.landezone/lager/ (12 Monatsdateien)
contract_version: 1.0
freshness_slo:    /* Lücke 2 */
$$;
COMMENT ON TABLE raw_lager.lager IS $$
owner:            Team C
classification:   intern
source_lineage:   @plattform.landezone/referenz/lager.csv
contract_version: 1.0
freshness_slo:    bei Änderung, verfügbar am Folgetag
$$;

-- ---------------------------------------------------------------
-- Kontrolle: Zeilen, Dateien, Tage, Artikel. Vergleichen Sie die Zeilen mit
-- der Stage: SELECT COUNT(*) FROM @plattform.landezone/lager/ (FILE_FORMAT => 'plattform.ff_csv');
SELECT COUNT(*)                    AS row_count,
       COUNT(DISTINCT quelldatei)  AS files,
       COUNT(DISTINCT datum)       AS days_with_data,
       COUNT(DISTINCT artikel_id)  AS articles
FROM raw_lager.bestand;

-- ---------------------------------------------------------------
-- Lücke 3: Welche Tage fehlen? Der Kalender des Plattform-Teams zeigt die
-- Lücken. Ergänzen Sie die Bedingung; datum ist in RAW noch Text.
SELECT d.datum
FROM mart.dim_datum d
WHERE NOT EXISTS (SELECT 1 FROM raw_lager.bestand b WHERE /* Lücke 3 */)
ORDER BY d.datum;
-- Frage für Review 1: Ist ein fehlender Tag ein Bestand null? Wie viele
-- Zeilen entstünden, wenn man den Vortag fortschreibt?
