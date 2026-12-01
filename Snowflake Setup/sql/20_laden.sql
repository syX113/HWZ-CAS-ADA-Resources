--  20_laden.sql
--  Laedt die Dateien aus dem Stage ANLIEFERUNG in die Rohtabellen.
--  Voraussetzung: Die GitHub Action hat die Dateien zuvor mit PUT abgelegt.
--
--  ON_ERROR = ABORT_STATEMENT: Ein Typfehler soll den Lauf abbrechen und nicht
--  stillschweigend Zeilen verwerfen. Die bekannten Auffaelligkeiten des
--  Datenbestands sind in den Spaltentypen beruecksichtigt.
--
--  Platzhalter:
--    ${WAREHOUSE}   Name des Compute Warehouse

USE ROLE ACCOUNTADMIN;
USE WAREHOUSE ${WAREHOUSE};

--  Shop ----------------------------------------------------------------------
COPY INTO SHOP.RAW.BESTELLUNG
    (quelldatei, bestell_id, kunde_id, bestelldatum, status, kanal, anzahl_artikel)
  FROM @REFERENZ.RAW.ANLIEFERUNG/shop/bestellung.csv.gz
  FILE_FORMAT = (FORMAT_NAME = REFERENZ.RAW.CSV_UTF8)
  ON_ERROR = ABORT_STATEMENT
  PURGE = FALSE;

COPY INTO SHOP.RAW.BESTELLPOSITION
    (quelldatei, bestell_id, position_nr, artikel_id, menge, einzelpreis, status)
  FROM @REFERENZ.RAW.ANLIEFERUNG/shop/bestellposition.csv.gz
  FILE_FORMAT = (FORMAT_NAME = REFERENZ.RAW.CSV_UTF8)
  ON_ERROR = ABORT_STATEMENT;

--  CRM -----------------------------------------------------------------------
COPY INTO CRM.RAW.KUNDE
    (quelldatei, kunde_id, name, email, alter_jahre, geschlecht, ort, plz,
     region, land, akquisitionskanal, segment, erfasst_am)
  FROM @REFERENZ.RAW.ANLIEFERUNG/crm/kunde.csv.gz
  FILE_FORMAT = (FORMAT_NAME = REFERENZ.RAW.CSV_UTF8)
  ON_ERROR = ABORT_STATEMENT;

--  PIM -----------------------------------------------------------------------
COPY INTO PIM.RAW.ARTIKEL
    (artikel_id, bezeichnung, marke, kategorie, abteilung, listenpreis,
     einstandspreis, sku, lager_id)
  FROM @REFERENZ.RAW.ANLIEFERUNG/pim/artikel.csv.gz
  FILE_FORMAT = (FORMAT_NAME = REFERENZ.RAW.CSV_UTF8)
  ON_ERROR = ABORT_STATEMENT;

COPY INTO PIM.RAW.PREISHISTORIE (artikel_id, gueltig_ab, listenpreis)
  FROM @REFERENZ.RAW.ANLIEFERUNG/pim/preishistorie.csv.gz
  FILE_FORMAT = (FORMAT_NAME = REFERENZ.RAW.CSV_UTF8)
  ON_ERROR = ABORT_STATEMENT;

--  Lager ---------------------------------------------------------------------
COPY INTO LAGER.RAW.BESTAND (quelldatei, datum, artikel_id, lager_id, bestand)
  FROM @REFERENZ.RAW.ANLIEFERUNG/lager/bestand.csv.gz
  FILE_FORMAT = (FORMAT_NAME = REFERENZ.RAW.CSV_UTF8)
  ON_ERROR = ABORT_STATEMENT;

--  Retouren ------------------------------------------------------------------
COPY INTO RETOURE.RAW.RETOURE
    (retoure_id, bestell_id, kunde_id, artikel_id, menge, grund_id, lager_id,
     retourdatum, retourwert)
  FROM @REFERENZ.RAW.ANLIEFERUNG/retoure/retoure.csv.gz
  FILE_FORMAT = (FORMAT_NAME = REFERENZ.RAW.CSV_UTF8)
  ON_ERROR = ABORT_STATEMENT;

--  Altsystem -----------------------------------------------------------------
COPY INTO ALTSYSTEM.RAW.RECHNUNGSZEILE
    (invoice, stockcode, description, quantity, invoicedate, price, customerid, country)
  FROM @REFERENZ.RAW.ANLIEFERUNG/altsystem/rechnungszeile.csv.gz
  FILE_FORMAT = (FORMAT_NAME = REFERENZ.RAW.CSV_UTF8)
  ON_ERROR = ABORT_STATEMENT;

--  Diese Datei ist Latin-1 kodiert und braucht ein eigenes Dateiformat.
COPY INTO ALTSYSTEM.RAW.ARTIKELCODE (stockcode, bezeichnung)
  FROM @REFERENZ.RAW.ANLIEFERUNG/altsystem/artikelcode.csv
  FILE_FORMAT = (FORMAT_NAME = REFERENZ.RAW.CSV_LATIN1)
  ON_ERROR = ABORT_STATEMENT;

--  Web-Tracking --------------------------------------------------------------
--  Der Satz wird als VARIANT uebernommen; quelldatei steht bereits im Objekt
--  und wird zusaetzlich in die eigene Spalte gehoben.
COPY INTO WEB.RAW.EVENT (quelldatei, satz)
  FROM (
    SELECT $1:quelldatei::VARCHAR, $1
    FROM @REFERENZ.RAW.ANLIEFERUNG/web/event.jsonl.gz
  )
  FILE_FORMAT = (FORMAT_NAME = REFERENZ.RAW.JSONL)
  ON_ERROR = ABORT_STATEMENT;

--  Referenz ------------------------------------------------------------------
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
  FROM (
    SELECT 'CH', $1
    FROM @REFERENZ.RAW.ANLIEFERUNG/referenz/feiertage_ch_2025.json
  )
  FILE_FORMAT = (FORMAT_NAME = REFERENZ.RAW.JSON_ARRAY)
  ON_ERROR = ABORT_STATEMENT;

COPY INTO REFERENZ.RAW.FEIERTAG (land, satz)
  FROM (
    SELECT 'GB', $1
    FROM @REFERENZ.RAW.ANLIEFERUNG/referenz/feiertage_gb_2025.json
  )
  FILE_FORMAT = (FORMAT_NAME = REFERENZ.RAW.JSON_ARRAY)
  ON_ERROR = ABORT_STATEMENT;

COPY INTO REFERENZ.RAW.WECHSELKURS (satz)
  FROM @REFERENZ.RAW.ANLIEFERUNG/referenz/wechselkurs_gbp_2025.json
  FILE_FORMAT = (FORMAT_NAME = REFERENZ.RAW.JSON_OBJEKT)
  ON_ERROR = ABORT_STATEMENT;
