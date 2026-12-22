-- =============================================================================
-- CAS Applied Data Analytics, Snowflake einrichten
-- =============================================================================
-- Einmal je Snowflake-Konto, vor Tag 7.
-- In Snowsight ein leeres SQL Worksheet öffnen, diesen ganzen Text einfügen
-- und alles ausführen: «Run All» im Menü neben dem Run-Button oben rechts,
-- oder Ctrl+Shift+Enter (Mac: Cmd+Shift+Return).
-- Rolle ACCOUNTADMIN; in einem neuen Trial-Konto ist sie voreingestellt.
--
-- Dauer: wenige Minuten. Das Skript ist wiederholbar: Ein zweiter Lauf lädt
-- die Rohtabellen neu und lässt eigene Tabellen in ARBEIT unberührt.
--
-- Legt an:
--   CAS_WH, CAS_WH_RM   Warehouse XSMALL und Kostenbremse (60 Credits je Monat)
--   WERKSTATT           Verbindung zum öffentlichen Kursrepository auf GitHub
--   SHOP, CRM, PIM, LAGER, RETOURE, ALTSYSTEM, WEB, REFERENZ
--                       eine Datenbank je Quellsystem, Schema RAW, Daten 2025
--   ARBEIT              leer, für eigene Tabellen ab Tag 7
--
-- Die letzte Query vergleicht 39 Kontrollwerte. Erwartet: in jeder Zeile ok.
-- =============================================================================

USE ROLE ACCOUNTADMIN;


-- -----------------------------------------------------------------------------
-- 1  Warehouse und Kostenbremse
-- -----------------------------------------------------------------------------
-- Das Warehouse hält nach 60 Sekunden ohne Query an. Die Kostenbremse
-- stoppt es, bevor das Guthaben des Trial-Kontos aufgebraucht ist.
-- Seit Juni 2026 entstehen neue Warehouses in den meisten Regionen als Gen2
-- (XSMALL 1.25 bis 1.35 Credits je Stunde statt 1) und mit eingeschalteter
-- Query Acceleration. Diese wird separat abgerechnet und ist hier abgeschaltet.

CREATE RESOURCE MONITOR IF NOT EXISTS CAS_WH_RM
  WITH CREDIT_QUOTA = 60
       FREQUENCY = MONTHLY
       START_TIMESTAMP = IMMEDIATELY
       TRIGGERS ON 75 PERCENT DO NOTIFY
                ON 90 PERCENT DO SUSPEND
                ON 100 PERCENT DO SUSPEND_IMMEDIATE;

CREATE WAREHOUSE IF NOT EXISTS CAS_WH
  WAREHOUSE_SIZE = XSMALL
  AUTO_SUSPEND = 60
  AUTO_RESUME = TRUE
  INITIALLY_SUSPENDED = TRUE
  ENABLE_QUERY_ACCELERATION = FALSE
  COMMENT = 'CAS Applied Data Analytics, Tage 7 und 8';

ALTER WAREHOUSE CAS_WH SET RESOURCE_MONITOR = CAS_WH_RM;

USE WAREHOUSE CAS_WH;


-- -----------------------------------------------------------------------------
-- 2  Verbindung zum Kursrepository
-- -----------------------------------------------------------------------------
-- Das Repository ist öffentlich, Zugangsdaten braucht es nicht. Über dieselbe
-- Integration legen Sie an Tag 7 und 8 einen Workspace aus dem Repository an.

CREATE DATABASE IF NOT EXISTS WERKSTATT COMMENT = 'Verbindung zum Kursrepository';
CREATE SCHEMA IF NOT EXISTS WERKSTATT.GIT;

CREATE API INTEGRATION IF NOT EXISTS GITHUB_INTEGRATION
  API_PROVIDER = git_https_api
  API_ALLOWED_PREFIXES = ('https://github.com/syX113/HWZ-CAS-ADA-Resources')
  ENABLED = TRUE
  COMMENT = 'Lesezugriff auf das öffentliche Kursrepository';

CREATE GIT REPOSITORY IF NOT EXISTS WERKSTATT.GIT.KURSREPOSITORY
  API_INTEGRATION = GITHUB_INTEGRATION
  ORIGIN = 'https://github.com/syX113/HWZ-CAS-ADA-Resources.git'
  COMMENT = 'Kursrepository: Übungen, Lösungen, Datenbestand 2025';

-- neuesten Stand holen, auch bei einem zweiten Lauf
ALTER GIT REPOSITORY WERKSTATT.GIT.KURSREPOSITORY FETCH;


-- -----------------------------------------------------------------------------
-- 3  Datenbanken, File Formats, Stage
-- -----------------------------------------------------------------------------

CREATE DATABASE IF NOT EXISTS SHOP      COMMENT = 'Shop-Backend: Bestellungen und Positionen';
CREATE DATABASE IF NOT EXISTS CRM       COMMENT = 'Kundenstamm, drei Vollabzüge';
CREATE DATABASE IF NOT EXISTS PIM       COMMENT = 'Artikelstamm und Preishistorie';
CREATE DATABASE IF NOT EXISTS LAGER     COMMENT = 'Tagesbestände des Kernsortiments';
CREATE DATABASE IF NOT EXISTS RETOURE   COMMENT = 'Retourenportal';
CREATE DATABASE IF NOT EXISTS ALTSYSTEM COMMENT = 'Übernommenes britisches Kassensystem';
CREATE DATABASE IF NOT EXISTS WEB       COMMENT = 'Web-Tracking, Event Stream';
CREATE DATABASE IF NOT EXISTS REFERENZ  COMMENT = 'Codelisten und API-Antworten';
CREATE DATABASE IF NOT EXISTS ARBEIT    COMMENT = 'Eigene Tabellen der Teilnehmenden';

CREATE SCHEMA IF NOT EXISTS SHOP.RAW;
CREATE SCHEMA IF NOT EXISTS CRM.RAW;
CREATE SCHEMA IF NOT EXISTS PIM.RAW;
CREATE SCHEMA IF NOT EXISTS LAGER.RAW;
CREATE SCHEMA IF NOT EXISTS RETOURE.RAW;
CREATE SCHEMA IF NOT EXISTS ALTSYSTEM.RAW;
CREATE SCHEMA IF NOT EXISTS WEB.RAW;
CREATE SCHEMA IF NOT EXISTS REFERENZ.RAW;

-- Die leeren Standardschemas PUBLIC der Quelldatenbanken stören in der Übersicht.
DROP SCHEMA IF EXISTS SHOP.PUBLIC;
DROP SCHEMA IF EXISTS CRM.PUBLIC;
DROP SCHEMA IF EXISTS PIM.PUBLIC;
DROP SCHEMA IF EXISTS LAGER.PUBLIC;
DROP SCHEMA IF EXISTS RETOURE.PUBLIC;
DROP SCHEMA IF EXISTS ALTSYSTEM.PUBLIC;
DROP SCHEMA IF EXISTS WEB.PUBLIC;
DROP SCHEMA IF EXISTS REFERENZ.PUBLIC;

-- File Formats: Semikolon, Kopfzeile, leeres Feld wird NULL.
CREATE OR REPLACE FILE FORMAT REFERENZ.RAW.CSV_UTF8
  TYPE = CSV
  FIELD_DELIMITER = ';'
  SKIP_HEADER = 1
  FIELD_OPTIONALLY_ENCLOSED_BY = '"'
  EMPTY_FIELD_AS_NULL = TRUE
  ENCODING = 'UTF8'
  COMPRESSION = AUTO;

-- Zwei Dateien sind in Latin-1 gespeichert. Das Encoding steht im File Format,
-- die Dateien bleiben unverändert.
CREATE OR REPLACE FILE FORMAT REFERENZ.RAW.CSV_LATIN1
  TYPE = CSV
  FIELD_DELIMITER = ';'
  SKIP_HEADER = 1
  FIELD_OPTIONALLY_ENCLOSED_BY = '"'
  EMPTY_FIELD_AS_NULL = TRUE
  ENCODING = 'ISO88591'
  COMPRESSION = AUTO;

-- Event Stream: ein JSON-Objekt je Zeile
CREATE OR REPLACE FILE FORMAT REFERENZ.RAW.JSONL
  TYPE = JSON
  COMPRESSION = AUTO;

-- Feiertage: ein JSON-Array, ein Satz je Element
CREATE OR REPLACE FILE FORMAT REFERENZ.RAW.JSON_ARRAY
  TYPE = JSON
  STRIP_OUTER_ARRAY = TRUE;

-- Wechselkurse: ein einzelnes JSON-Objekt
CREATE OR REPLACE FILE FORMAT REFERENZ.RAW.JSON_OBJEKT
  TYPE = JSON
  STRIP_OUTER_ARRAY = FALSE;

-- Internal Stage für die Lieferdateien
CREATE STAGE IF NOT EXISTS REFERENZ.RAW.ANLIEFERUNG
  DIRECTORY = (ENABLE = TRUE)
  COMMENT = 'Lieferdateien aus dem Ordner daten/ des Kursrepositorys';


-- -----------------------------------------------------------------------------
-- 4  Rohtabellen
-- -----------------------------------------------------------------------------
-- Der Raw Layer bildet die Lieferung ab und verändert nichts an ihr.
-- quelldatei: Lieferdatei, aus der die Zeile stammt.

CREATE OR REPLACE TABLE SHOP.RAW.BESTELLUNG (
  quelldatei      VARCHAR(64)   NOT NULL COMMENT 'Tagesdatei',
  bestell_id      VARCHAR(8),
  kunde_id        VARCHAR(8)             COMMENT '1495 Zeilen ohne Stammsatz im CRM',
  bestelldatum    TIMESTAMP_NTZ          COMMENT 'lokale Zeit',
  status          VARCHAR(16)            COMMENT '25 Zeilen ohne Wert',
  kanal           VARCHAR(16),
  anzahl_artikel  NUMBER(3,0),
  geladen_am      TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP()
) COMMENT = 'Shop-Backend, 365 Tagesdateien, eine davon leer';

-- einzelpreis bleibt Text: Zwölf Zeilen tragen ein Komma als Dezimalzeichen.
-- Eine Zahlenspalte würde das Laden abbrechen.
CREATE OR REPLACE TABLE SHOP.RAW.BESTELLPOSITION (
  quelldatei      VARCHAR(64)   NOT NULL COMMENT 'Tagesdatei',
  bestell_id      VARCHAR(16)            COMMENT '141 Zeilen ohne gültige Bestellung',
  position_nr     NUMBER(4,0),
  artikel_id      VARCHAR(8),
  menge           NUMBER(4,0)            COMMENT '6 Zeilen mit Menge 0',
  einzelpreis     VARCHAR(16)            COMMENT 'Text, 12 Zeilen mit Komma',
  status          VARCHAR(16),
  geladen_am      TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP()
) COMMENT = 'Shop-Backend, Bestellpositionen';

-- Die Quellspalte alter heisst hier alter_jahre: ALTER ist ein reserviertes
-- Wort und müsste sonst in jeder Query in Anführungszeichen stehen.
CREATE OR REPLACE TABLE CRM.RAW.KUNDE (
  quelldatei          VARCHAR(64)  NOT NULL COMMENT 'Vollabzug',
  kunde_id            VARCHAR(8),
  name                VARCHAR(128)          COMMENT 'Dubletten in Grossbuchstaben',
  email               VARCHAR(128),
  alter_jahre         NUMBER(3,0)           COMMENT 'Quellspalte alter',
  geschlecht          VARCHAR(1),
  ort                 VARCHAR(64),
  plz                 VARCHAR(16),
  region              VARCHAR(64),
  land                VARCHAR(64),
  akquisitionskanal   VARCHAR(16),
  segment             VARCHAR(16),
  erfasst_am          DATE,
  geladen_am          TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP()
) COMMENT = 'CRM, drei Vollabzüge übereinander';

CREATE OR REPLACE TABLE PIM.RAW.ARTIKEL (
  artikel_id      VARCHAR(8),
  bezeichnung     VARCHAR(256),
  marke           VARCHAR(128),
  kategorie       VARCHAR(64)            COMMENT '60 Zeilen ohne Wert',
  abteilung       VARCHAR(16),
  listenpreis     NUMBER(10,2),
  einstandspreis  NUMBER(12,4),
  sku             VARCHAR(64),
  lager_id        VARCHAR(4),
  geladen_am      TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP()
) COMMENT = 'PIM, Artikelstamm';

CREATE OR REPLACE TABLE PIM.RAW.PREISHISTORIE (
  artikel_id      VARCHAR(8),
  gueltig_ab      DATE,
  listenpreis     NUMBER(10,2),
  geladen_am      TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP()
) COMMENT = 'PIM, Preishistorie ohne Gültigkeitsende';

CREATE OR REPLACE TABLE LAGER.RAW.BESTAND (
  quelldatei      VARCHAR(64)   NOT NULL COMMENT 'Monatsdatei',
  datum           DATE                   COMMENT '357 von 365 Tagen',
  artikel_id      VARCHAR(8),
  lager_id        VARCHAR(4),
  bestand         NUMBER(9,0)            COMMENT 'semi-additiv',
  geladen_am      TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP()
) COMMENT = 'Lagerverwaltung, Tagesbestand';

CREATE OR REPLACE TABLE RETOURE.RAW.RETOURE (
  retoure_id      VARCHAR(8),
  bestell_id      VARCHAR(16)            COMMENT '53 Zeilen ohne gültige Bestellung',
  kunde_id        VARCHAR(8),
  artikel_id      VARCHAR(8),
  menge           NUMBER(4,0),
  grund_id        VARCHAR(4),
  lager_id        VARCHAR(4),
  retourdatum     DATE,
  retourwert      NUMBER(12,2),
  geladen_am      TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP()
) COMMENT = 'Retourenportal';

-- Das übernommene System liefert englische Spaltennamen; sie bleiben so.
CREATE OR REPLACE TABLE ALTSYSTEM.RAW.RECHNUNGSZEILE (
  invoice         VARCHAR(16)            COMMENT 'Präfix C bei Storno',
  stockcode       VARCHAR(32),
  description     VARCHAR(256),
  quantity        NUMBER(9,0)            COMMENT 'bei Stornozeilen negativ',
  invoicedate     TIMESTAMP_NTZ,
  price           NUMBER(12,2)           COMMENT 'GBP',
  customerid      VARCHAR(16)            COMMENT '127216 Zeilen ohne Wert',
  country         VARCHAR(64),
  geladen_am      TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP()
) COMMENT = 'Altsystem UK, Beträge in GBP';

CREATE OR REPLACE TABLE ALTSYSTEM.RAW.ARTIKELCODE (
  stockcode       VARCHAR(32),
  bezeichnung     VARCHAR(256),
  geladen_am      TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP()
) COMMENT = 'Altsystem UK, Codeliste, Quelldatei Latin-1';

-- Der Event Stream bleibt semistrukturiert; das Auflösen in Spalten ist
-- Aufgabe des Core Layers. Zugriff: satz:event_id::VARCHAR
CREATE OR REPLACE TABLE WEB.RAW.EVENT (
  quelldatei      VARCHAR(64)   NOT NULL COMMENT 'Micro-Batch oder Nachlieferung',
  satz            VARIANT                COMMENT 'Event, unverändert',
  geladen_am      TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP()
) COMMENT = 'Web-Tracking, Timestamps in UTC, mit Dubletten';

CREATE OR REPLACE TABLE REFERENZ.RAW.LAGER (
  lager_id        VARCHAR(4),
  bezeichnung     VARCHAR(64),
  breitengrad     NUMBER(9,6),
  laengengrad     NUMBER(9,6),
  geladen_am      TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP()
) COMMENT = 'Zehn Verteilzentren';

CREATE OR REPLACE TABLE REFERENZ.RAW.KANAL (
  kanal_id        VARCHAR(16),
  gefuehrt_von    VARCHAR(16)            COMMENT 'Shop, Web-Tracking oder beide',
  bezeichnung     VARCHAR(64),
  geladen_am      TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP()
) COMMENT = 'Sieben Kanäle aus zwei Vokabularen';

CREATE OR REPLACE TABLE REFERENZ.RAW.RETOURENGRUND (
  grund_id        VARCHAR(4),
  bezeichnung     VARCHAR(64),
  obergruppe      VARCHAR(32),
  geladen_am      TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP()
) COMMENT = 'Sechs Retourengründe, Quelldatei Latin-1';

CREATE OR REPLACE TABLE REFERENZ.RAW.FEIERTAG (
  land            VARCHAR(2),
  satz            VARIANT,
  geladen_am      TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP()
) COMMENT = 'Feiertage CH und GB, Antwort von Nager.Date';

CREATE OR REPLACE TABLE REFERENZ.RAW.WECHSELKURS (
  satz            VARIANT,
  geladen_am      TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP()
) COMMENT = 'Kurse GBP 2025, Antwort von Frankfurter';


-- -----------------------------------------------------------------------------
-- 5  Lieferdateien aus dem Repository in die Stage kopieren
-- -----------------------------------------------------------------------------
-- Ordnerweise, damit die Ordner aus daten/ in der Stage gleich heissen.

COPY FILES INTO @REFERENZ.RAW.ANLIEFERUNG/shop/bestellung/
  FROM @WERKSTATT.GIT.KURSREPOSITORY/branches/main/daten/shop/bestellung/;
COPY FILES INTO @REFERENZ.RAW.ANLIEFERUNG/shop/bestellposition/
  FROM @WERKSTATT.GIT.KURSREPOSITORY/branches/main/daten/shop/bestellposition/;
COPY FILES INTO @REFERENZ.RAW.ANLIEFERUNG/crm/
  FROM @WERKSTATT.GIT.KURSREPOSITORY/branches/main/daten/crm/;
COPY FILES INTO @REFERENZ.RAW.ANLIEFERUNG/pim/
  FROM @WERKSTATT.GIT.KURSREPOSITORY/branches/main/daten/pim/;
COPY FILES INTO @REFERENZ.RAW.ANLIEFERUNG/lager/
  FROM @WERKSTATT.GIT.KURSREPOSITORY/branches/main/daten/lager/;
COPY FILES INTO @REFERENZ.RAW.ANLIEFERUNG/retoure/
  FROM @WERKSTATT.GIT.KURSREPOSITORY/branches/main/daten/retoure/;
COPY FILES INTO @REFERENZ.RAW.ANLIEFERUNG/altsystem/
  FROM @WERKSTATT.GIT.KURSREPOSITORY/branches/main/daten/altsystem/;
COPY FILES INTO @REFERENZ.RAW.ANLIEFERUNG/web/erstlieferung/
  FROM @WERKSTATT.GIT.KURSREPOSITORY/branches/main/daten/web/erstlieferung/;
COPY FILES INTO @REFERENZ.RAW.ANLIEFERUNG/web/
  FROM @WERKSTATT.GIT.KURSREPOSITORY/branches/main/daten/web/
  FILES = ('nachlieferung_1.jsonl.gz', 'nachlieferung_2.jsonl.gz', 'nachlieferung_3.jsonl.gz');
COPY FILES INTO @REFERENZ.RAW.ANLIEFERUNG/referenz/
  FROM @WERKSTATT.GIT.KURSREPOSITORY/branches/main/daten/referenz/;

ALTER STAGE REFERENZ.RAW.ANLIEFERUNG REFRESH;


-- -----------------------------------------------------------------------------
-- 6  Rohtabellen laden
-- -----------------------------------------------------------------------------
-- ON_ERROR = ABORT_STATEMENT: Beim ersten Fehler bricht das Laden ab, damit
-- keine Zeilen unbemerkt fehlen. quelldatei ist der Dateiname ohne Ordner und
-- ohne .gz.

COPY INTO SHOP.RAW.BESTELLUNG
    (quelldatei, bestell_id, kunde_id, bestelldatum, status, kanal, anzahl_artikel)
  FROM (SELECT REPLACE(SPLIT_PART(METADATA$FILENAME, '/', -1), '.gz', ''),
               $1, $2, $3, $4, $5, $6
        FROM @REFERENZ.RAW.ANLIEFERUNG/shop/bestellung/)
  FILE_FORMAT = (FORMAT_NAME = REFERENZ.RAW.CSV_UTF8)
  ON_ERROR = ABORT_STATEMENT;

COPY INTO SHOP.RAW.BESTELLPOSITION
    (quelldatei, bestell_id, position_nr, artikel_id, menge, einzelpreis, status)
  FROM (SELECT REPLACE(SPLIT_PART(METADATA$FILENAME, '/', -1), '.gz', ''),
               $1, $2, $3, $4, $5, $6
        FROM @REFERENZ.RAW.ANLIEFERUNG/shop/bestellposition/)
  FILE_FORMAT = (FORMAT_NAME = REFERENZ.RAW.CSV_UTF8)
  ON_ERROR = ABORT_STATEMENT;

COPY INTO CRM.RAW.KUNDE
    (quelldatei, kunde_id, name, email, alter_jahre, geschlecht, ort, plz,
     region, land, akquisitionskanal, segment, erfasst_am)
  FROM (SELECT REPLACE(SPLIT_PART(METADATA$FILENAME, '/', -1), '.gz', ''),
               $1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12
        FROM @REFERENZ.RAW.ANLIEFERUNG/crm/)
  FILE_FORMAT = (FORMAT_NAME = REFERENZ.RAW.CSV_UTF8)
  ON_ERROR = ABORT_STATEMENT;

COPY INTO PIM.RAW.ARTIKEL
    (artikel_id, bezeichnung, marke, kategorie, abteilung, listenpreis,
     einstandspreis, sku, lager_id)
  FROM @REFERENZ.RAW.ANLIEFERUNG/pim/artikel.csv
  FILE_FORMAT = (FORMAT_NAME = REFERENZ.RAW.CSV_UTF8)
  ON_ERROR = ABORT_STATEMENT;

COPY INTO PIM.RAW.PREISHISTORIE (artikel_id, gueltig_ab, listenpreis)
  FROM @REFERENZ.RAW.ANLIEFERUNG/pim/preishistorie.csv
  FILE_FORMAT = (FORMAT_NAME = REFERENZ.RAW.CSV_UTF8)
  ON_ERROR = ABORT_STATEMENT;

COPY INTO LAGER.RAW.BESTAND (quelldatei, datum, artikel_id, lager_id, bestand)
  FROM (SELECT REPLACE(SPLIT_PART(METADATA$FILENAME, '/', -1), '.gz', ''),
               $1, $2, $3, $4
        FROM @REFERENZ.RAW.ANLIEFERUNG/lager/)
  FILE_FORMAT = (FORMAT_NAME = REFERENZ.RAW.CSV_UTF8)
  ON_ERROR = ABORT_STATEMENT;

COPY INTO RETOURE.RAW.RETOURE
    (retoure_id, bestell_id, kunde_id, artikel_id, menge, grund_id, lager_id,
     retourdatum, retourwert)
  FROM @REFERENZ.RAW.ANLIEFERUNG/retoure/retoure.csv
  FILE_FORMAT = (FORMAT_NAME = REFERENZ.RAW.CSV_UTF8)
  ON_ERROR = ABORT_STATEMENT;

COPY INTO ALTSYSTEM.RAW.RECHNUNGSZEILE
    (invoice, stockcode, description, quantity, invoicedate, price, customerid, country)
  FROM @REFERENZ.RAW.ANLIEFERUNG/altsystem/rechnungszeile.csv.gz
  FILE_FORMAT = (FORMAT_NAME = REFERENZ.RAW.CSV_UTF8)
  ON_ERROR = ABORT_STATEMENT;

COPY INTO ALTSYSTEM.RAW.ARTIKELCODE (stockcode, bezeichnung)
  FROM @REFERENZ.RAW.ANLIEFERUNG/altsystem/artikelcode.csv
  FILE_FORMAT = (FORMAT_NAME = REFERENZ.RAW.CSV_LATIN1)
  ON_ERROR = ABORT_STATEMENT;

-- 73 Micro-Batches der Erstlieferung und drei Nachlieferungen
COPY INTO WEB.RAW.EVENT (quelldatei, satz)
  FROM (SELECT REPLACE(SPLIT_PART(METADATA$FILENAME, '/', -1), '.gz', ''), $1
        FROM @REFERENZ.RAW.ANLIEFERUNG/web/)
  FILE_FORMAT = (FORMAT_NAME = REFERENZ.RAW.JSONL)
  ON_ERROR = ABORT_STATEMENT;

COPY INTO REFERENZ.RAW.LAGER (lager_id, bezeichnung, breitengrad, laengengrad)
  FROM @REFERENZ.RAW.ANLIEFERUNG/referenz/lager.csv
  FILE_FORMAT = (FORMAT_NAME = REFERENZ.RAW.CSV_UTF8)
  ON_ERROR = ABORT_STATEMENT;

COPY INTO REFERENZ.RAW.KANAL (kanal_id, gefuehrt_von, bezeichnung)
  FROM @REFERENZ.RAW.ANLIEFERUNG/referenz/kanal.csv
  FILE_FORMAT = (FORMAT_NAME = REFERENZ.RAW.CSV_UTF8)
  ON_ERROR = ABORT_STATEMENT;

COPY INTO REFERENZ.RAW.RETOURENGRUND (grund_id, bezeichnung, obergruppe)
  FROM @REFERENZ.RAW.ANLIEFERUNG/referenz/retourengrund.csv
  FILE_FORMAT = (FORMAT_NAME = REFERENZ.RAW.CSV_LATIN1)
  ON_ERROR = ABORT_STATEMENT;

COPY INTO REFERENZ.RAW.FEIERTAG (land, satz)
  FROM (SELECT 'CH', $1 FROM @REFERENZ.RAW.ANLIEFERUNG/referenz/feiertage_ch_2025.json)
  FILE_FORMAT = (FORMAT_NAME = REFERENZ.RAW.JSON_ARRAY)
  ON_ERROR = ABORT_STATEMENT;

COPY INTO REFERENZ.RAW.FEIERTAG (land, satz)
  FROM (SELECT 'GB', $1 FROM @REFERENZ.RAW.ANLIEFERUNG/referenz/feiertage_gb_2025.json)
  FILE_FORMAT = (FORMAT_NAME = REFERENZ.RAW.JSON_ARRAY)
  ON_ERROR = ABORT_STATEMENT;

COPY INTO REFERENZ.RAW.WECHSELKURS (satz)
  FROM (SELECT $1 FROM @REFERENZ.RAW.ANLIEFERUNG/referenz/wechselkurs_gbp_2025.json)
  FILE_FORMAT = (FORMAT_NAME = REFERENZ.RAW.JSON_OBJEKT)
  ON_ERROR = ABORT_STATEMENT;


-- -----------------------------------------------------------------------------
-- 7  Kontrolle
-- -----------------------------------------------------------------------------
-- Jede Zeile vergleicht einen Wert mit dem Kontrollwert aus dem Datenbestand.
-- Abweichungen stehen oben. Erwartet: 39 Zeilen mit ok.

WITH
valid_line AS (
  SELECT p.menge * TO_DECIMAL(REPLACE(p.einzelpreis, ',', '.'), 12, 2) AS line_value
  FROM SHOP.RAW.BESTELLPOSITION p
  JOIN SHOP.RAW.BESTELLUNG b ON b.bestell_id = p.bestell_id
  WHERE b.status <> 'storniert' OR b.status IS NULL
),
web_event AS (
  SELECT satz:event_id::VARCHAR      AS event_id,
         satz:zeitpunkt_utc::VARCHAR AS event_time_utc
  FROM WEB.RAW.EVENT
),
checks (check_name, expected, actual) AS (
            SELECT 'Zeilen SHOP.RAW.BESTELLUNG', '58110', TO_VARCHAR(COUNT(*)) FROM SHOP.RAW.BESTELLUNG
  UNION ALL SELECT 'Zeilen SHOP.RAW.BESTELLPOSITION', '84310', TO_VARCHAR(COUNT(*)) FROM SHOP.RAW.BESTELLPOSITION
  UNION ALL SELECT 'Zeilen CRM.RAW.KUNDE', '262878', TO_VARCHAR(COUNT(*)) FROM CRM.RAW.KUNDE
  UNION ALL SELECT 'Zeilen PIM.RAW.ARTIKEL', '29120', TO_VARCHAR(COUNT(*)) FROM PIM.RAW.ARTIKEL
  UNION ALL SELECT 'Zeilen PIM.RAW.PREISHISTORIE', '49429', TO_VARCHAR(COUNT(*)) FROM PIM.RAW.PREISHISTORIE
  UNION ALL SELECT 'Zeilen LAGER.RAW.BESTAND', '1782501', TO_VARCHAR(COUNT(*)) FROM LAGER.RAW.BESTAND
  UNION ALL SELECT 'Zeilen RETOURE.RAW.RETOURE', '8581', TO_VARCHAR(COUNT(*)) FROM RETOURE.RAW.RETOURE
  UNION ALL SELECT 'Zeilen ALTSYSTEM.RAW.RECHNUNGSZEILE', '516384', TO_VARCHAR(COUNT(*)) FROM ALTSYSTEM.RAW.RECHNUNGSZEILE
  UNION ALL SELECT 'Zeilen ALTSYSTEM.RAW.ARTIKELCODE', '3955', TO_VARCHAR(COUNT(*)) FROM ALTSYSTEM.RAW.ARTIKELCODE
  UNION ALL SELECT 'Zeilen WEB.RAW.EVENT', '830157', TO_VARCHAR(COUNT(*)) FROM WEB.RAW.EVENT
  UNION ALL SELECT 'Zeilen REFERENZ.RAW.LAGER', '10', TO_VARCHAR(COUNT(*)) FROM REFERENZ.RAW.LAGER
  UNION ALL SELECT 'Zeilen REFERENZ.RAW.KANAL', '7', TO_VARCHAR(COUNT(*)) FROM REFERENZ.RAW.KANAL
  UNION ALL SELECT 'Zeilen REFERENZ.RAW.RETOURENGRUND', '6', TO_VARCHAR(COUNT(*)) FROM REFERENZ.RAW.RETOURENGRUND
  UNION ALL SELECT 'Zeilen REFERENZ.RAW.FEIERTAG', '46', TO_VARCHAR(COUNT(*)) FROM REFERENZ.RAW.FEIERTAG
  UNION ALL SELECT 'Zeilen REFERENZ.RAW.WECHSELKURS', '1', TO_VARCHAR(COUNT(*)) FROM REFERENZ.RAW.WECHSELKURS
  UNION ALL SELECT 'Tagesdateien mit Bestellungen', '364', TO_VARCHAR(COUNT(DISTINCT quelldatei)) FROM SHOP.RAW.BESTELLUNG
  UNION ALL SELECT 'Vollabzüge im CRM', '3', TO_VARCHAR(COUNT(DISTINCT quelldatei)) FROM CRM.RAW.KUNDE
  UNION ALL SELECT 'Monatsdateien Lager', '12', TO_VARCHAR(COUNT(DISTINCT quelldatei)) FROM LAGER.RAW.BESTAND
  UNION ALL SELECT 'Lieferdateien Web-Tracking', '76', TO_VARCHAR(COUNT(DISTINCT quelldatei)) FROM WEB.RAW.EVENT
  UNION ALL SELECT 'Bestellungen storniert', '8657', TO_VARCHAR(COUNT(*)) FROM SHOP.RAW.BESTELLUNG WHERE status = 'storniert'
  UNION ALL SELECT 'Bestellungen ohne Status', '25', TO_VARCHAR(COUNT(*)) FROM SHOP.RAW.BESTELLUNG WHERE status IS NULL
  UNION ALL SELECT 'Positionen mit Dezimalkomma', '12', TO_VARCHAR(COUNT(*)) FROM SHOP.RAW.BESTELLPOSITION WHERE einzelpreis LIKE '%,%'
  UNION ALL SELECT 'Positionen ohne gültige Bestellung', '141', TO_VARCHAR(COUNT(*)) FROM SHOP.RAW.BESTELLPOSITION p
              WHERE NOT EXISTS (SELECT 1 FROM SHOP.RAW.BESTELLUNG b WHERE b.bestell_id = p.bestell_id)
  UNION ALL SELECT 'Kunden eindeutig', '94043', TO_VARCHAR(COUNT(DISTINCT kunde_id)) FROM CRM.RAW.KUNDE
  UNION ALL SELECT 'Artikel ohne Kategorie', '60', TO_VARCHAR(COUNT(*)) FROM PIM.RAW.ARTIKEL WHERE kategorie IS NULL
  UNION ALL SELECT 'Artikel im Kernsortiment', '4993', TO_VARCHAR(COUNT(DISTINCT artikel_id)) FROM LAGER.RAW.BESTAND
  UNION ALL SELECT 'Tage mit Bestandsdaten', '357', TO_VARCHAR(COUNT(DISTINCT datum)) FROM LAGER.RAW.BESTAND
  UNION ALL SELECT 'Retouren ohne gültige Bestellung', '53', TO_VARCHAR(COUNT(*)) FROM RETOURE.RAW.RETOURE r
              WHERE NOT EXISTS (SELECT 1 FROM SHOP.RAW.BESTELLUNG b WHERE b.bestell_id = r.bestell_id)
  UNION ALL SELECT 'Altsystem Stornozeilen', '8928', TO_VARCHAR(COUNT(*)) FROM ALTSYSTEM.RAW.RECHNUNGSZEILE WHERE invoice LIKE 'C%'
  UNION ALL SELECT 'Altsystem ohne Kundennummer', '127216', TO_VARCHAR(COUNT(*)) FROM ALTSYSTEM.RAW.RECHNUNGSZEILE WHERE customerid IS NULL
  UNION ALL SELECT 'Umsatz CHF ohne Stornierungen', '4299423.38', TO_VARCHAR(SUM(line_value)) FROM valid_line
  UNION ALL SELECT 'Retourwert CHF', '523656.97', TO_VARCHAR(SUM(retourwert)) FROM RETOURE.RAW.RETOURE
  UNION ALL SELECT 'Altsystem Umsatz GBP ohne Storno', '10005767.74', TO_VARCHAR(SUM(quantity * price))
              FROM ALTSYSTEM.RAW.RECHNUNGSZEILE WHERE invoice NOT LIKE 'C%'
  UNION ALL SELECT 'Bestand am 31.12.2025', '79024', TO_VARCHAR(SUM(bestand)) FROM LAGER.RAW.BESTAND WHERE datum = '2025-12-31'
  UNION ALL SELECT 'Events eindeutig', '828657', TO_VARCHAR(COUNT(DISTINCT event_id)) FROM web_event
  UNION ALL SELECT 'Events im Geschäftsjahr', '828407', TO_VARCHAR(COUNT(DISTINCT event_id)) FROM web_event
              WHERE event_time_utc < '2026-01-01'
  UNION ALL SELECT 'Latin-1 richtig gelesen', 'Größe passt nicht', MAX(bezeichnung) FROM REFERENZ.RAW.RETOURENGRUND WHERE grund_id = 'G1'
  UNION ALL SELECT 'Feiertage Schweiz landesweit', '4', TO_VARCHAR(COUNT(*)) FROM REFERENZ.RAW.FEIERTAG
              WHERE land = 'CH' AND satz:global::BOOLEAN = TRUE
  UNION ALL SELECT 'Kurstage im Wechselkurs', '256', TO_VARCHAR(COUNT(*))
              FROM REFERENZ.RAW.WECHSELKURS, LATERAL FLATTEN(input => satz:rates)
)
SELECT IFF(expected = actual, 'ok', 'ABWEICHUNG') AS result,
       check_name, expected, actual
FROM checks
ORDER BY result, check_name;
