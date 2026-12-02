-- Vorbereitung 1: Core Layer anlegen
-- Legt den bereinigten Core Layer ARBEIT.CORE an. Quelle sind die Raw-Tabellen
-- in SHOP.RAW, CRM.RAW und PIM.RAW; sie bleiben unverändert.

-- ---------------------------------------------------------------
-- Ausführen
-- Wann: einmal zu Beginn des Tages, bei der Anbindung des Repositorys.
-- Snowflake: nach ALTER GIT REPOSITORY WERKSTATT.GIT.KURSREPOSITORY FETCH;
--   EXECUTE IMMEDIATE FROM @WERKSTATT.GIT.KURSREPOSITORY/branches/main/tag07_sql/vorbereitung-1_core-layer.sql;
-- Lokal: erledigt der Befehl load von local_duckdb.py.
-- Wiederholbar: Jeder Lauf ersetzt die Tabellen vollständig.

-- ---------------------------------------------------------------
-- Was bereinigt wird
-- Der Core Layer korrigiert nur, was eindeutig ist (Dezimalkomma, Dubletten,
-- 'nan' als Ort, zwei Schreibweisen von Ländern).
-- Fehlende Werte bleiben fehlend; welche Zeilen eine Auswertung ausschliesst,
-- entscheidet die Auswertung und nicht dieser Layer.

CREATE SCHEMA IF NOT EXISTS ARBEIT.CORE;


-- ---------------------------------------------------------------
-- ARBEIT.CORE.BESTELLUNG
-- Grain: eine Zeile je Bestellung (58'110 Zeilen).
-- bestelltag als Datum für Kalender und Gültigkeitszeiträume.
-- 25 Bestellungen ohne Status bleiben ohne Status.
CREATE OR REPLACE TABLE ARBEIT.CORE.BESTELLUNG AS
SELECT bestell_id,
       kunde_id,
       bestelldatum,
       CAST(bestelldatum AS DATE) AS bestelltag,
       status,
       kanal,
       anzahl_artikel,
       quelldatei
FROM   SHOP.RAW.BESTELLUNG;


-- ---------------------------------------------------------------
-- ARBEIT.CORE.BESTELLPOSITION
-- Grain: eine Zeile je Bestellposition (84'310 Zeilen).
-- einzelpreis wird zur Zahl; 12 Werte mit Dezimalkomma werden umgeschrieben.
-- 141 Positionen ohne Bestellkopf bleiben erhalten.
CREATE OR REPLACE TABLE ARBEIT.CORE.BESTELLPOSITION AS
SELECT bestell_id,
       position_nr,
       artikel_id,
       menge,
       CAST(REPLACE(einzelpreis, ',', '.') AS NUMBER(12,2))         AS einzelpreis,
       menge * CAST(REPLACE(einzelpreis, ',', '.') AS NUMBER(12,2)) AS umsatz,
       status,
       quelldatei
FROM   SHOP.RAW.BESTELLPOSITION;


-- ---------------------------------------------------------------
-- ARBEIT.CORE.KUNDE_ABZUG
-- Grain: eine Zeile je Abzug und Kunde (262'764 Zeilen).
-- Drei Vollabzüge (15.3., 15.7., 15.11.2025). Innerhalb eines Abzugs gibt es
-- 37, 38 und 39 Dubletten; sie unterscheiden sich nur im Namen, der in
-- Grossbuchstaben steht. Behalten wird die Zeile mit normaler Schreibweise.
-- Wo der Ort fehlt, schreibt das CRM meist 'nan' (je Abzug rund 800 Zeilen);
-- daraus wird NULL. Deutschland und España (9 Zeilen) heissen wie alle
-- anderen Länder englisch: 16 Schreibweisen im Raw Layer, 14 Länder danach.
CREATE OR REPLACE TABLE ARBEIT.CORE.KUNDE_ABZUG AS
SELECT CAST(SUBSTR(quelldatei, 7, 10) AS DATE) AS abzug_am,
       kunde_id,
       name,
       email,
       alter_jahre,
       geschlecht,
       NULLIF(ort, 'nan')         AS ort,
       plz,
       region,
       CASE land WHEN 'Deutschland' THEN 'Germany'
                 WHEN 'España'      THEN 'Spain'
                 ELSE land END      AS land,
       akquisitionskanal,
       segment,
       erfasst_am
FROM   CRM.RAW.KUNDE
QUALIFY ROW_NUMBER() OVER (
            PARTITION BY quelldatei, kunde_id
            ORDER BY CASE WHEN name = UPPER(name) THEN 1 ELSE 0 END, name) = 1;


-- ---------------------------------------------------------------
-- ARBEIT.CORE.KUNDE
-- Grain: eine Zeile je Kunde, Stand des letzten Abzugs (94'043 Zeilen).
CREATE OR REPLACE TABLE ARBEIT.CORE.KUNDE AS
SELECT kunde_id,
       name,
       email,
       alter_jahre,
       geschlecht,
       ort,
       plz,
       region,
       land,
       akquisitionskanal,
       segment,
       erfasst_am,
       abzug_am AS stand_am
FROM   ARBEIT.CORE.KUNDE_ABZUG
QUALIFY ROW_NUMBER() OVER (PARTITION BY kunde_id ORDER BY abzug_am DESC) = 1;


-- ---------------------------------------------------------------
-- ARBEIT.CORE.ARTIKEL
-- Grain: eine Zeile je Artikel (29'120 Zeilen).
-- listenpreis ist der Preis zu Jahresbeginn; Änderungen stehen in PREISHISTORIE.
-- 60 Artikel ohne Kategorie bleiben ohne Kategorie.
CREATE OR REPLACE TABLE ARBEIT.CORE.ARTIKEL AS
SELECT artikel_id,
       bezeichnung,
       marke,
       kategorie,
       abteilung,
       listenpreis,
       einstandspreis,
       lager_id
FROM   PIM.RAW.ARTIKEL;


-- ---------------------------------------------------------------
-- ARBEIT.CORE.PREISHISTORIE
-- Grain: eine Zeile je Artikel und Gültigkeitsbeginn (49'429 Zeilen).
-- Die Quelle kennt nur den Beginn; das Ende ergänzt die Dimension.
CREATE OR REPLACE TABLE ARBEIT.CORE.PREISHISTORIE AS
SELECT artikel_id,
       gueltig_ab,
       listenpreis
FROM   PIM.RAW.PREISHISTORIE;


-- ---------------------------------------------------------------
-- Kontrolle
-- Zeilen je Tabelle
SELECT 'BESTELLUNG' AS table_name, COUNT(*) AS row_count FROM ARBEIT.CORE.BESTELLUNG
UNION ALL SELECT 'BESTELLPOSITION', COUNT(*) FROM ARBEIT.CORE.BESTELLPOSITION
UNION ALL SELECT 'KUNDE_ABZUG', COUNT(*) FROM ARBEIT.CORE.KUNDE_ABZUG
UNION ALL SELECT 'KUNDE', COUNT(*) FROM ARBEIT.CORE.KUNDE
UNION ALL SELECT 'ARTIKEL', COUNT(*) FROM ARBEIT.CORE.ARTIKEL
UNION ALL SELECT 'PREISHISTORIE', COUNT(*) FROM ARBEIT.CORE.PREISHISTORIE;
-- erwartet: BESTELLUNG 58'110, BESTELLPOSITION 84'310, KUNDE_ABZUG 262'764,
-- KUNDE 94'043, ARTIKEL 29'120, PREISHISTORIE 49'429
