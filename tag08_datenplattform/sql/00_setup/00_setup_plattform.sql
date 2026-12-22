-- Plattform einrichten
-- Plattform-Team (Dozierende), einmal vor dem Kurstag, Rolle ACCOUNTADMIN
--
-- Richtet auf der Kursinstanz die Datenbank CAS_ADA für den Projekttag ein:
-- Schemas je Layer, je Team eine Rolle und ein Warehouse, File Formats und
-- die Landing Zone mit den Lieferdateien (ohne die drei Nachlieferungen).
--
-- Voraussetzung: `Snowflake Setup/setup.sql` und `Snowflake Setup/kursbenutzer.sql`
-- sind auf der Kursinstanz gelaufen (Warehouse CAS_WH, Resource Monitor
-- CAS_WH_RM, Git-Repository WERKSTATT.GIT.KURSREPOSITORY, Benutzer KURS01 bis
-- KURS20).
-- Das Skript ist wiederholbar.

USE ROLE ACCOUNTADMIN;
USE WAREHOUSE CAS_WH;

-- ---------------------------------------------------------------
-- 1  Datenbank und Schemas: ein RAW-Namensraum je Quellsystem, dann CORE und MART
CREATE DATABASE IF NOT EXISTS cas_ada
  COMMENT = 'Projekttag 8: gemeinsame Datenplattform der vier Teams';
CREATE SCHEMA IF NOT EXISTS cas_ada.plattform    COMMENT = 'Landing Zone und File Formats';
CREATE SCHEMA IF NOT EXISTS cas_ada.raw_referenz COMMENT = 'Referenzdaten des Plattform-Teams';
CREATE SCHEMA IF NOT EXISTS cas_ada.raw_shop     COMMENT = 'Shop-Backend, Team A';
CREATE SCHEMA IF NOT EXISTS cas_ada.raw_crm      COMMENT = 'CRM, Team A';
CREATE SCHEMA IF NOT EXISTS cas_ada.raw_pim      COMMENT = 'PIM, Team B';
CREATE SCHEMA IF NOT EXISTS cas_ada.raw_web      COMMENT = 'Web-Tracking, Team B';
CREATE SCHEMA IF NOT EXISTS cas_ada.raw_lager    COMMENT = 'Lagerverwaltung, Team C';
CREATE SCHEMA IF NOT EXISTS cas_ada.raw_retoure  COMMENT = 'Retourenportal, Team D';
CREATE SCHEMA IF NOT EXISTS cas_ada.core         COMMENT = 'bereinigt, typisiert, konformiert';
CREATE SCHEMA IF NOT EXISTS cas_ada.mart         COMMENT = 'Dimensionen und Fact Tables';
CREATE SCHEMA IF NOT EXISTS cas_ada.qualitaet    COMMENT = 'Prüf-Queries und Zwischenstände';
DROP SCHEMA IF EXISTS cas_ada.public;

-- ---------------------------------------------------------------
-- 2  Je Team ein Warehouse: Kosten sind zuordenbar, Teams blockieren sich nicht.
--    Neue Warehouses entstehen seit Juni 2026 als Gen2 (BCR-2250) und hätten
--    Query Acceleration eingeschaltet (BCR-2269). Deren Credits rechnet
--    Snowflake getrennt vom Warehouse ab; deshalb ausgeschaltet wie bei CAS_WH.
CREATE WAREHOUSE IF NOT EXISTS wh_team_a WAREHOUSE_SIZE = XSMALL AUTO_SUSPEND = 60
  AUTO_RESUME = TRUE INITIALLY_SUSPENDED = TRUE ENABLE_QUERY_ACCELERATION = FALSE;
CREATE WAREHOUSE IF NOT EXISTS wh_team_b WAREHOUSE_SIZE = XSMALL AUTO_SUSPEND = 60
  AUTO_RESUME = TRUE INITIALLY_SUSPENDED = TRUE ENABLE_QUERY_ACCELERATION = FALSE;
CREATE WAREHOUSE IF NOT EXISTS wh_team_c WAREHOUSE_SIZE = XSMALL AUTO_SUSPEND = 60
  AUTO_RESUME = TRUE INITIALLY_SUSPENDED = TRUE ENABLE_QUERY_ACCELERATION = FALSE;
CREATE WAREHOUSE IF NOT EXISTS wh_team_d WAREHOUSE_SIZE = XSMALL AUTO_SUSPEND = 60
  AUTO_RESUME = TRUE INITIALLY_SUSPENDED = TRUE ENABLE_QUERY_ACCELERATION = FALSE;
-- derselbe Resource Monitor wie CAS_WH begrenzt die Credits der Warehouses;
-- ENABLE_QUERY_ACCELERATION auch hier, falls ein Warehouse schon bestand
ALTER WAREHOUSE wh_team_a SET RESOURCE_MONITOR = CAS_WH_RM ENABLE_QUERY_ACCELERATION = FALSE;
ALTER WAREHOUSE wh_team_b SET RESOURCE_MONITOR = CAS_WH_RM ENABLE_QUERY_ACCELERATION = FALSE;
ALTER WAREHOUSE wh_team_c SET RESOURCE_MONITOR = CAS_WH_RM ENABLE_QUERY_ACCELERATION = FALSE;
ALTER WAREHOUSE wh_team_d SET RESOURCE_MONITOR = CAS_WH_RM ENABLE_QUERY_ACCELERATION = FALSE;

-- ---------------------------------------------------------------
-- 3  Je Team eine Rolle. Leserecht haben alle überall; Schreibrecht im eigenen
--    RAW-Namensraum sowie in CORE, MART und QUALITAET. Wer ein Objekt anlegt,
--    besitzt es: Die Rolle ist der technische Teil von «owner».
CREATE ROLE IF NOT EXISTS team_a;
CREATE ROLE IF NOT EXISTS team_b;
CREATE ROLE IF NOT EXISTS team_c;
CREATE ROLE IF NOT EXISTS team_d;
GRANT ROLE team_a TO ROLE SYSADMIN;
GRANT ROLE team_b TO ROLE SYSADMIN;
GRANT ROLE team_c TO ROLE SYSADMIN;
GRANT ROLE team_d TO ROLE SYSADMIN;

EXECUTE IMMEDIATE $$
DECLARE
  teams ARRAY DEFAULT ARRAY_CONSTRUCT('team_a', 'team_b', 'team_c', 'team_d');
  shared ARRAY DEFAULT ARRAY_CONSTRUCT('core', 'mart', 'qualitaet');
  t VARCHAR;
  s VARCHAR;
BEGIN
  FOR i IN 0 TO ARRAY_SIZE(teams) - 1 DO
    t := teams[i]::VARCHAR;
    EXECUTE IMMEDIATE 'GRANT USAGE, OPERATE ON WAREHOUSE wh_' || t || ' TO ROLE ' || t;
    EXECUTE IMMEDIATE 'GRANT USAGE ON DATABASE cas_ada TO ROLE ' || t;
    EXECUTE IMMEDIATE 'GRANT USAGE ON ALL SCHEMAS IN DATABASE cas_ada TO ROLE ' || t;
    EXECUTE IMMEDIATE 'GRANT SELECT ON ALL TABLES IN DATABASE cas_ada TO ROLE ' || t;
    EXECUTE IMMEDIATE 'GRANT SELECT ON FUTURE TABLES IN DATABASE cas_ada TO ROLE ' || t;
    EXECUTE IMMEDIATE 'GRANT SELECT ON ALL VIEWS IN DATABASE cas_ada TO ROLE ' || t;
    EXECUTE IMMEDIATE 'GRANT SELECT ON FUTURE VIEWS IN DATABASE cas_ada TO ROLE ' || t;
    FOR j IN 0 TO ARRAY_SIZE(shared) - 1 DO
      s := shared[j]::VARCHAR;
      EXECUTE IMMEDIATE 'GRANT CREATE TABLE, CREATE VIEW, CREATE SEQUENCE ON SCHEMA cas_ada.'
                        || s || ' TO ROLE ' || t;
    END FOR;
  END FOR;
  RETURN 'Rechte gesetzt';
END;
$$;

-- eigener RAW-Namensraum je Team; Team B braucht zusätzlich STREAM und TASK
GRANT CREATE TABLE ON SCHEMA cas_ada.raw_shop    TO ROLE team_a;
GRANT CREATE TABLE ON SCHEMA cas_ada.raw_crm     TO ROLE team_a;
GRANT CREATE TABLE ON SCHEMA cas_ada.raw_pim     TO ROLE team_b;
GRANT CREATE TABLE, CREATE STREAM, CREATE TASK ON SCHEMA cas_ada.raw_web TO ROLE team_b;
GRANT EXECUTE TASK ON ACCOUNT TO ROLE team_b;
GRANT CREATE TABLE ON SCHEMA cas_ada.raw_lager   TO ROLE team_c;
GRANT CREATE TABLE ON SCHEMA cas_ada.raw_retoure TO ROLE team_d;

-- Zuteilung der Kursbenutzer: am Kurstag anpassen, drei Personen je Team
GRANT ROLE team_a TO USER KURS01;  GRANT ROLE team_a TO USER KURS02;  GRANT ROLE team_a TO USER KURS03;
GRANT ROLE team_b TO USER KURS04;  GRANT ROLE team_b TO USER KURS05;  GRANT ROLE team_b TO USER KURS06;
GRANT ROLE team_c TO USER KURS07;  GRANT ROLE team_c TO USER KURS08;  GRANT ROLE team_c TO USER KURS09;
GRANT ROLE team_d TO USER KURS10;  GRANT ROLE team_d TO USER KURS11;  GRANT ROLE team_d TO USER KURS12;

-- ---------------------------------------------------------------
-- 4  File Formats: Semikolon, Kopfzeile, leeres Feld wird NULL
CREATE FILE FORMAT IF NOT EXISTS cas_ada.plattform.ff_csv
  TYPE = CSV FIELD_DELIMITER = ';' SKIP_HEADER = 1 FIELD_OPTIONALLY_ENCLOSED_BY = '"'
  EMPTY_FIELD_AS_NULL = TRUE ENCODING = 'UTF8'
  COMMENT = 'CSV, UTF-8';
CREATE FILE FORMAT IF NOT EXISTS cas_ada.plattform.ff_csv_latin1
  TYPE = CSV FIELD_DELIMITER = ';' SKIP_HEADER = 1 FIELD_OPTIONALLY_ENCLOSED_BY = '"'
  EMPTY_FIELD_AS_NULL = TRUE ENCODING = 'ISO88591'
  COMMENT = 'CSV, Latin-1';
CREATE FILE FORMAT IF NOT EXISTS cas_ada.plattform.ff_json
  TYPE = JSON STRIP_OUTER_ARRAY = FALSE
  COMMENT = 'JSON Lines, ein Objekt je Zeile';
CREATE FILE FORMAT IF NOT EXISTS cas_ada.plattform.ff_json_array
  TYPE = JSON STRIP_OUTER_ARRAY = TRUE
  COMMENT = 'JSON-Array, ein Satz je Element';
GRANT USAGE ON ALL FILE FORMATS IN SCHEMA cas_ada.plattform TO ROLE team_a;
GRANT USAGE ON ALL FILE FORMATS IN SCHEMA cas_ada.plattform TO ROLE team_b;
GRANT USAGE ON ALL FILE FORMATS IN SCHEMA cas_ada.plattform TO ROLE team_c;
GRANT USAGE ON ALL FILE FORMATS IN SCHEMA cas_ada.plattform TO ROLE team_d;

-- ---------------------------------------------------------------
-- 5  Landing Zone: interne Stage mit Verzeichnistabelle, ein Ordner je Quellsystem
CREATE STAGE IF NOT EXISTS cas_ada.plattform.landezone
  DIRECTORY = (ENABLE = TRUE)
  COMMENT = 'Lieferdateien wie geliefert, ein Ordner je Quellsystem';
GRANT READ ON STAGE cas_ada.plattform.landezone TO ROLE team_a;
GRANT READ ON STAGE cas_ada.plattform.landezone TO ROLE team_b;
GRANT READ ON STAGE cas_ada.plattform.landezone TO ROLE team_c;
GRANT READ ON STAGE cas_ada.plattform.landezone TO ROLE team_d;

-- ---------------------------------------------------------------
-- 6  Lieferdateien aus dem Kursrepository in die Landing Zone kopieren.
--    Die drei Nachlieferungen des Event Streams folgen am Kurstag (20_setup_nachlieferung.sql).
--    Ohne Git-Anbindung: in Snowsight unter Data, Databases, CAS_ADA, PLATTFORM,
--    Stages, LANDEZONE die Dateien mit «+ Files» in dieselben Ordner hochladen.
ALTER GIT REPOSITORY WERKSTATT.GIT.KURSREPOSITORY FETCH;

COPY FILES INTO @cas_ada.plattform.landezone/shop/bestellung/
  FROM @WERKSTATT.GIT.KURSREPOSITORY/branches/main/daten/shop/bestellung/;
COPY FILES INTO @cas_ada.plattform.landezone/shop/bestellposition/
  FROM @WERKSTATT.GIT.KURSREPOSITORY/branches/main/daten/shop/bestellposition/;
COPY FILES INTO @cas_ada.plattform.landezone/crm/
  FROM @WERKSTATT.GIT.KURSREPOSITORY/branches/main/daten/crm/;
COPY FILES INTO @cas_ada.plattform.landezone/pim/
  FROM @WERKSTATT.GIT.KURSREPOSITORY/branches/main/daten/pim/;
COPY FILES INTO @cas_ada.plattform.landezone/lager/
  FROM @WERKSTATT.GIT.KURSREPOSITORY/branches/main/daten/lager/;
COPY FILES INTO @cas_ada.plattform.landezone/retoure/
  FROM @WERKSTATT.GIT.KURSREPOSITORY/branches/main/daten/retoure/;
COPY FILES INTO @cas_ada.plattform.landezone/referenz/
  FROM @WERKSTATT.GIT.KURSREPOSITORY/branches/main/daten/referenz/;
COPY FILES INTO @cas_ada.plattform.landezone/web/erstlieferung/
  FROM @WERKSTATT.GIT.KURSREPOSITORY/branches/main/daten/web/erstlieferung/;

-- interne Stage: Verzeichnistabelle nach dem Kopieren nachführen
ALTER STAGE cas_ada.plattform.landezone REFRESH;

-- Kontrolle: 365 + 365 + 3 + 2 + 12 + 1 + 6 + 73 = 827 Dateien
SELECT SPLIT_PART(relative_path, '/', 1) AS source_system, COUNT(*) AS files
FROM DIRECTORY(@cas_ada.plattform.landezone)
GROUP BY 1
ORDER BY 1;
