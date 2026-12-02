-- Lösung: Team C, Sprint 1: Lagerverwaltung unverändert laden
-- Format: Lücke im Gerüst | Richtzeit: 40 Minuten | Sozialform: im Team
-- Aufgabe: tag08_datenplattform/sql/10_raw/team-c_lager.sql | Tipps und Begründung: Lösungen/tag08_datenplattform/sql/10_raw/team-c_lager.md
--
-- Objekte           raw_lager.bestand, raw_lager.lager
-- Grain             eine Zeile je Zeile der Lieferdatei
-- Kontrollwert      1'782'501 aus 12 Monatsdateien, 357 Tage mit Daten;
--                   10 Verteilzentren
-- Ladeschnitt       1.1.2026, 00.00 Uhr Europe/Zurich
-- Kontext           Rolle TEAM_C, Warehouse WH_TEAM_C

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
-- Monatsdateien sind mit gzip gepackt; COMPRESSION = AUTO erkennt das
COPY INTO raw_lager.bestand
FROM (SELECT $1, $2, $3, $4,
             METADATA$FILENAME, METADATA$FILE_ROW_NUMBER, METADATA$START_SCAN_TIME
      FROM @plattform.landezone/lager/)
FILE_FORMAT = (FORMAT_NAME = 'plattform.ff_csv')
PATTERN = '.*bestand_2025-[0-9]{2}[.]csv[.]gz'
ON_ERROR = ABORT_STATEMENT;

-- ---------------------------------------------------------------
-- Stammliste der Verteilzentren aus den Referenzdaten
COPY INTO raw_lager.lager
FROM (SELECT $1, $2, $3, $4,
             METADATA$FILENAME, METADATA$FILE_ROW_NUMBER, METADATA$START_SCAN_TIME
      FROM @plattform.landezone/referenz/lager.csv)
FILE_FORMAT = (FORMAT_NAME = 'plattform.ff_csv')
ON_ERROR = ABORT_STATEMENT;

COMMENT ON TABLE raw_lager.bestand IS $$
owner:            Team C
classification:   intern
source_lineage:   @plattform.landezone/lager/ (12 Monatsdateien)
contract_version: 1.0
freshness_slo:    Tagesstand des Vortags, verfügbar ab 03.00
$$;
COMMENT ON TABLE raw_lager.lager IS $$
owner:            Team C
classification:   intern
source_lineage:   @plattform.landezone/referenz/lager.csv
contract_version: 1.0
freshness_slo:    bei Änderung, verfügbar am Folgetag
$$;

-- ---------------------------------------------------------------
-- Kontrolle: Zeilen, Dateien, Tage, Artikel
SELECT COUNT(*)                    AS row_count,      -- 1'782'501
       COUNT(DISTINCT quelldatei)  AS files,          -- 12
       COUNT(DISTINCT datum)       AS days_with_data, -- 357
       COUNT(DISTINCT artikel_id)  AS articles        -- 4'993
FROM raw_lager.bestand;

-- ---------------------------------------------------------------
-- Welche Tage fehlen? Der Kalender des Plattform-Teams zeigt die Lücken.
SELECT d.datum
FROM mart.dim_datum d
WHERE NOT EXISTS (SELECT 1 FROM raw_lager.bestand b WHERE b.datum = TO_VARCHAR(d.datum, 'YYYY-MM-DD'))
ORDER BY d.datum;
-- erwartet: 3.2., 4.2., 17.3., 6.4., 20.7., 9.9., 24.11., 8.12.

-- ---------------------------------------------------------------
-- Beschluss: Ein fehlender Tag ist kein Bestand null. Fortschreiben ergäbe
-- 365 x 4'993 = 1'822'445 Zeilen; der Kurs kennzeichnet die Tage nur (CORE).
