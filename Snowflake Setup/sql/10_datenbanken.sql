--  10_datenbanken.sql
--  Eine Datenbank je Quellsystem, darin das Schema RAW mit den Tabellen.
--  Die Rohschicht bildet die Lieferung ab und veraendert nichts an ihr.
--
--  Platzhalter:
--    ${WAREHOUSE}   Name des Compute Warehouse

USE ROLE ACCOUNTADMIN;
USE WAREHOUSE ${WAREHOUSE};

--  ---------------------------------------------------------------------------
--  1  Datenbanken und Schemas
--  ---------------------------------------------------------------------------
CREATE DATABASE IF NOT EXISTS SHOP      COMMENT = 'Shop-Backend, Bestellungen und Positionen';
CREATE DATABASE IF NOT EXISTS CRM       COMMENT = 'Kundenstamm, drei Vollabzuege';
CREATE DATABASE IF NOT EXISTS PIM       COMMENT = 'Artikelstamm und Preishistorie';
CREATE DATABASE IF NOT EXISTS LAGER     COMMENT = 'Tagesbestaende des Kernsortiments';
CREATE DATABASE IF NOT EXISTS RETOURE   COMMENT = 'Retourenportal';
CREATE DATABASE IF NOT EXISTS ALTSYSTEM COMMENT = 'Uebernommenes britisches Kassensystem';
CREATE DATABASE IF NOT EXISTS WEB       COMMENT = 'Web-Tracking, Ereignisstrom';
CREATE DATABASE IF NOT EXISTS REFERENZ  COMMENT = 'Codelisten und Schnittstellenantworten';

CREATE SCHEMA IF NOT EXISTS SHOP.RAW;
CREATE SCHEMA IF NOT EXISTS CRM.RAW;
CREATE SCHEMA IF NOT EXISTS PIM.RAW;
CREATE SCHEMA IF NOT EXISTS LAGER.RAW;
CREATE SCHEMA IF NOT EXISTS RETOURE.RAW;
CREATE SCHEMA IF NOT EXISTS ALTSYSTEM.RAW;
CREATE SCHEMA IF NOT EXISTS WEB.RAW;
CREATE SCHEMA IF NOT EXISTS REFERENZ.RAW;

--  Die Standardschemas PUBLIC werden nicht gebraucht.
DROP SCHEMA IF EXISTS SHOP.PUBLIC;
DROP SCHEMA IF EXISTS CRM.PUBLIC;
DROP SCHEMA IF EXISTS PIM.PUBLIC;
DROP SCHEMA IF EXISTS LAGER.PUBLIC;
DROP SCHEMA IF EXISTS RETOURE.PUBLIC;
DROP SCHEMA IF EXISTS ALTSYSTEM.PUBLIC;
DROP SCHEMA IF EXISTS WEB.PUBLIC;
DROP SCHEMA IF EXISTS REFERENZ.PUBLIC;

--  ---------------------------------------------------------------------------
--  2  Dateiformate
--  Sie liegen in REFERENZ.RAW und werden von allen Datenbanken verwendet.
--  ---------------------------------------------------------------------------
CREATE FILE FORMAT IF NOT EXISTS REFERENZ.RAW.CSV_UTF8
  TYPE = CSV
  FIELD_DELIMITER = ';'
  SKIP_HEADER = 1
  FIELD_OPTIONALLY_ENCLOSED_BY = '"'
  EMPTY_FIELD_AS_NULL = TRUE
  TRIM_SPACE = FALSE
  ENCODING = 'UTF8'
  COMPRESSION = AUTO
  COMMENT = 'Semikolon, Kopfzeile, UTF-8. Leeres Feld wird NULL.';

--  Zwei Dateien des Kursstands sind Latin-1 kodiert. Das ist eine gesetzte
--  Schwierigkeit und wird ueber das Dateiformat aufgeloest, nicht durch
--  Umwandeln der Datei.
CREATE FILE FORMAT IF NOT EXISTS REFERENZ.RAW.CSV_LATIN1
  TYPE = CSV
  FIELD_DELIMITER = ';'
  SKIP_HEADER = 1
  FIELD_OPTIONALLY_ENCLOSED_BY = '"'
  EMPTY_FIELD_AS_NULL = TRUE
  ENCODING = 'ISO88591'
  COMPRESSION = AUTO
  COMMENT = 'Wie CSV_UTF8, jedoch Latin-1 kodiert.';

--  Ein Satz je Zeile, keine umschliessende Klammer.
CREATE FILE FORMAT IF NOT EXISTS REFERENZ.RAW.JSONL
  TYPE = JSON
  STRIP_OUTER_ARRAY = FALSE
  COMPRESSION = AUTO
  COMMENT = 'JSON Lines, ein Objekt je Zeile.';

--  Die Antwort von Nager.Date ist ein Array, das in Saetze aufgeloest wird.
CREATE FILE FORMAT IF NOT EXISTS REFERENZ.RAW.JSON_ARRAY
  TYPE = JSON
  STRIP_OUTER_ARRAY = TRUE
  COMPRESSION = AUTO
  COMMENT = 'JSON-Array, ein Satz je Element.';

--  Die Antwort von Frankfurter ist ein einzelnes Objekt.
CREATE FILE FORMAT IF NOT EXISTS REFERENZ.RAW.JSON_OBJEKT
  TYPE = JSON
  STRIP_OUTER_ARRAY = FALSE
  COMPRESSION = AUTO
  COMMENT = 'Ein JSON-Objekt je Datei.';

--  ---------------------------------------------------------------------------
--  3  Stage fuer die Anlieferung
--  ---------------------------------------------------------------------------
CREATE STAGE IF NOT EXISTS REFERENZ.RAW.ANLIEFERUNG
  DIRECTORY = (ENABLE = TRUE)
  COMMENT = 'Interner Stage, in den die GitHub Action die Dateien legt.';

--  ---------------------------------------------------------------------------
--  4  Tabellen
--  Die Spalte quelldatei belegt, aus welcher Lieferdatei eine Zeile stammt.
--  geladen_am haelt den Zeitpunkt des Ladelaufs fest.
--  ---------------------------------------------------------------------------

--  Shop ----------------------------------------------------------------------
CREATE OR REPLACE TABLE SHOP.RAW.BESTELLUNG (
  quelldatei      VARCHAR(64)    NOT NULL COMMENT 'Name der Tagesdatei',
  bestell_id      VARCHAR(8)              COMMENT 'Business Key',
  kunde_id        VARCHAR(8)              COMMENT '1495 Zeilen ohne Stammsatz im CRM',
  bestelldatum    TIMESTAMP_NTZ           COMMENT 'lokale Zeit',
  status          VARCHAR(16)             COMMENT '25 Zeilen ohne Wert',
  kanal           VARCHAR(16)             COMMENT 'Vokabular des Shops',
  anzahl_artikel  NUMBER(3,0)             COMMENT 'Angabe der Quelle',
  geladen_am      TIMESTAMP_NTZ  DEFAULT CURRENT_TIMESTAMP()
) COMMENT = 'Rohschicht Shop-Backend, 365 Tagesdateien, eine davon leer';

--  einzelpreis bleibt Text: zwoelf Zeilen tragen ein Komma als Dezimalzeichen.
--  Eine numerische Spalte wuerde den Ladelauf abbrechen und die gesetzte
--  Schwierigkeit beseitigen, statt sie in die Kernschicht zu tragen.
CREATE OR REPLACE TABLE SHOP.RAW.BESTELLPOSITION (
  quelldatei      VARCHAR(64)    NOT NULL,
  bestell_id      VARCHAR(16)             COMMENT '141 Zeilen ohne gueltige Bestellung',
  position_nr     NUMBER(4,0),
  artikel_id      VARCHAR(8),
  menge           NUMBER(4,0)             COMMENT '6 Zeilen mit Wert null',
  einzelpreis     VARCHAR(16)             COMMENT 'Text, 12 Zeilen mit Komma statt Punkt',
  status          VARCHAR(16),
  geladen_am      TIMESTAMP_NTZ  DEFAULT CURRENT_TIMESTAMP()
) COMMENT = 'Rohschicht Shop-Backend, Positionen';

--  CRM -----------------------------------------------------------------------
--  Die Quellspalte heisst alter. ALTER ist in Snowflake ein reserviertes Wort
--  und muesste in jeder Abfrage in Anfuehrungszeichen stehen. Die Spalte heisst
--  hier alter_jahre; die Abweichung ist in AUFBEREITUNG.md vermerkt.
CREATE OR REPLACE TABLE CRM.RAW.KUNDE (
  quelldatei          VARCHAR(64)   NOT NULL COMMENT 'Vollabzug, aus dem die Zeile stammt',
  kunde_id            VARCHAR(8),
  name                VARCHAR(128)           COMMENT 'Dubletten stehen in Grossbuchstaben',
  email               VARCHAR(128),
  alter_jahre         NUMBER(3,0)            COMMENT 'Quellspalte: alter',
  geschlecht          VARCHAR(1),
  ort                 VARCHAR(64),
  plz                 VARCHAR(16)            COMMENT 'Text, landesabhaengiges Format',
  region              VARCHAR(64),
  land                VARCHAR(64),
  akquisitionskanal   VARCHAR(16),
  segment             VARCHAR(16)            COMMENT 'Merkmal fuer Type 2',
  erfasst_am          DATE,
  geladen_am          TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP()
) COMMENT = 'Rohschicht CRM, drei Vollabzuege uebereinander';

--  PIM -----------------------------------------------------------------------
CREATE OR REPLACE TABLE PIM.RAW.ARTIKEL (
  artikel_id      VARCHAR(8),
  bezeichnung     VARCHAR(256),
  marke           VARCHAR(128),
  kategorie       VARCHAR(64)             COMMENT '60 Zeilen ohne Wert',
  abteilung       VARCHAR(16),
  listenpreis     NUMBER(10,2),
  einstandspreis  NUMBER(12,4),
  sku             VARCHAR(64),
  lager_id        VARCHAR(4),
  geladen_am      TIMESTAMP_NTZ  DEFAULT CURRENT_TIMESTAMP()
) COMMENT = 'Rohschicht PIM, Artikelstamm';

CREATE OR REPLACE TABLE PIM.RAW.PREISHISTORIE (
  artikel_id      VARCHAR(8),
  gueltig_ab      DATE,
  listenpreis     NUMBER(10,2),
  geladen_am      TIMESTAMP_NTZ  DEFAULT CURRENT_TIMESTAMP()
) COMMENT = 'Rohschicht PIM, Preishistorie ohne Gueltigkeitsende';

--  Lager ---------------------------------------------------------------------
CREATE OR REPLACE TABLE LAGER.RAW.BESTAND (
  quelldatei      VARCHAR(64)    NOT NULL COMMENT 'Monatsdatei',
  datum           DATE                    COMMENT '357 von 365 Tagen',
  artikel_id      VARCHAR(8)              COMMENT 'nur Kernsortiment, 4993 Artikel',
  lager_id        VARCHAR(4),
  bestand         NUMBER(9,0)             COMMENT 'semi-additiv, immer groesser als null',
  geladen_am      TIMESTAMP_NTZ  DEFAULT CURRENT_TIMESTAMP()
) COMMENT = 'Rohschicht Lagerverwaltung, Tagesschnappschuss';

--  Retouren ------------------------------------------------------------------
CREATE OR REPLACE TABLE RETOURE.RAW.RETOURE (
  retoure_id      VARCHAR(8),
  bestell_id      VARCHAR(16)             COMMENT '53 Zeilen ohne gueltige Bestellung',
  kunde_id        VARCHAR(8),
  artikel_id      VARCHAR(8),
  menge           NUMBER(4,0),
  grund_id        VARCHAR(4),
  lager_id        VARCHAR(4),
  retourdatum     DATE,
  retourwert      NUMBER(12,2),
  geladen_am      TIMESTAMP_NTZ  DEFAULT CURRENT_TIMESTAMP()
) COMMENT = 'Rohschicht Retourenportal';

--  Altsystem -----------------------------------------------------------------
--  Die Spaltennamen bleiben englisch, wie sie das uebernommene System liefert.
CREATE OR REPLACE TABLE ALTSYSTEM.RAW.RECHNUNGSZEILE (
  invoice         VARCHAR(16)             COMMENT 'Praefix C bei Storno',
  stockcode       VARCHAR(32)             COMMENT 'eigener Nummernkreis',
  description     VARCHAR(256),
  quantity        NUMBER(9,0)             COMMENT 'bei Stornozeilen negativ',
  invoicedate     TIMESTAMP_NTZ,
  price           NUMBER(12,2)            COMMENT 'in GBP',
  customerid      VARCHAR(16)             COMMENT '127216 Zeilen ohne Wert',
  country         VARCHAR(64)             COMMENT '38 Werte, uneinheitlich geschrieben',
  geladen_am      TIMESTAMP_NTZ  DEFAULT CURRENT_TIMESTAMP()
) COMMENT = 'Rohschicht Altsystem UK, echte Daten aus Online Retail II';

CREATE OR REPLACE TABLE ALTSYSTEM.RAW.ARTIKELCODE (
  stockcode       VARCHAR(32),
  bezeichnung     VARCHAR(256),
  geladen_am      TIMESTAMP_NTZ  DEFAULT CURRENT_TIMESTAMP()
) COMMENT = 'Rohschicht Altsystem UK, Codeliste, Quelldatei Latin-1 kodiert';

--  Web-Tracking --------------------------------------------------------------
--  Der Ereignisstrom bleibt in der Rohschicht semistrukturiert. Das Aufloesen
--  in Spalten ist Aufgabe der Kernschicht.
CREATE OR REPLACE TABLE WEB.RAW.EVENT (
  quelldatei      VARCHAR(64)    NOT NULL COMMENT 'Mikro-Batch oder Nachlieferung',
  satz            VARIANT                 COMMENT 'Ereignis, unveraendert',
  geladen_am      TIMESTAMP_NTZ  DEFAULT CURRENT_TIMESTAMP()
) COMMENT = 'Rohschicht Web-Tracking, 830157 Zeilen mit Dubletten';

--  Referenz ------------------------------------------------------------------
CREATE OR REPLACE TABLE REFERENZ.RAW.LAGER (
  lager_id        VARCHAR(4),
  bezeichnung     VARCHAR(64),
  breitengrad     NUMBER(9,6),
  laengengrad     NUMBER(9,6),
  geladen_am      TIMESTAMP_NTZ  DEFAULT CURRENT_TIMESTAMP()
) COMMENT = 'Zehn Verteilzentren';

CREATE OR REPLACE TABLE REFERENZ.RAW.KANAL (
  kanal_id        VARCHAR(16),
  gefuehrt_von    VARCHAR(16)             COMMENT 'Shop, Web-Tracking oder beide',
  bezeichnung     VARCHAR(64),
  geladen_am      TIMESTAMP_NTZ  DEFAULT CURRENT_TIMESTAMP()
) COMMENT = 'Sieben Werte aus zwei Vokabularen';

CREATE OR REPLACE TABLE REFERENZ.RAW.RETOURENGRUND (
  grund_id        VARCHAR(4),
  bezeichnung     VARCHAR(64),
  obergruppe      VARCHAR(32),
  geladen_am      TIMESTAMP_NTZ  DEFAULT CURRENT_TIMESTAMP()
) COMMENT = 'Sechs Gruende, Quelldatei Latin-1 kodiert';

CREATE OR REPLACE TABLE REFERENZ.RAW.FEIERTAG (
  land            VARCHAR(2),
  satz            VARIANT,
  geladen_am      TIMESTAMP_NTZ  DEFAULT CURRENT_TIMESTAMP()
) COMMENT = 'Antwort von Nager.Date, unveraendert';

CREATE OR REPLACE TABLE REFERENZ.RAW.WECHSELKURS (
  satz            VARIANT,
  geladen_am      TIMESTAMP_NTZ  DEFAULT CURRENT_TIMESTAMP()
) COMMENT = 'Antwort von Frankfurter, ein Objekt mit 256 Kurstagen';
