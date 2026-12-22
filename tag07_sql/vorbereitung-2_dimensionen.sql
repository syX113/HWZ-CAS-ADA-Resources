-- Vorbereitung 2: Dimensionen anlegen
-- Legt die drei Dimensionen des Star Schemas in ARBEIT.MART an:
-- DIM_DATUM, DIM_KUNDE (Type 2) und DIM_ARTIKEL (Type 2).
-- Die Fact Table bauen Sie selbst (uebung-4_fact-table-laden.sql).

-- ---------------------------------------------------------------
-- Ausführen
-- Voraussetzung: vorbereitung-1_core-layer.sql ist gelaufen.
-- Wann: vor Übung 4, spätestens nach dem Kapitel zur Historisierung.
-- Snowflake: nach ALTER GIT REPOSITORY WERKSTATT.GIT.KURSREPOSITORY FETCH;
--   EXECUTE IMMEDIATE FROM @WERKSTATT.GIT.KURSREPOSITORY/branches/main/tag07_sql/vorbereitung-2_dimensionen.sql;
-- Lokal: erledigt der Befehl load von local_duckdb.py.
-- Wiederholbar: Jeder Lauf baut die Dimensionen von Grund auf neu.

CREATE SCHEMA IF NOT EXISTS ARBEIT.MART;

-- ---------------------------------------------------------------
-- ARBEIT.MART.DIM_DATUM
-- Grain: eine Zeile je Kalendertag.
-- Der Zeitraum folgt aus den Bestellungen, gerundet auf ganze Monate
-- (2025-01-01 bis 2025-12-31, 365 Zeilen). GENERATOR liefert 1000 leere
-- Zeilen; ROW_NUMBER nummeriert sie lückenlos, SEQ4 allein wäre es nicht.
-- datum_sid ist die Zahl JJJJMMTT, etwa 20250315. Feiertage: die landesweiten
-- Feiertage der Schweiz aus REFERENZ.RAW.FEIERTAG (Nager.Date, 4 Tage). Die
-- Datei stammt aus der Version v3 der API, die den deutschen Namen führt
-- (localName); global heisst in der Version v4 von Tag 5 nationalHoliday.
CREATE OR REPLACE TABLE ARBEIT.MART.DIM_DATUM AS
WITH bounds AS (
    SELECT CAST(DATE_TRUNC('month', MIN(bestelltag)) AS DATE) AS first_day,
           LAST_DAY(MAX(bestelltag))                          AS last_day
    FROM   ARBEIT.CORE.BESTELLUNG
),
days AS (
    SELECT b.first_day + CAST(ROW_NUMBER() OVER (ORDER BY SEQ4()) - 1 AS INTEGER) AS datum
    FROM   TABLE(GENERATOR(ROWCOUNT => 1000)) g
    CROSS JOIN bounds b
),
holidays AS (
    SELECT satz:date::DATE         AS holiday_date,
           satz:localName::VARCHAR AS holiday_name
    FROM   REFERENZ.RAW.FEIERTAG
    WHERE  land = 'CH' AND satz:global::BOOLEAN
)
SELECT YEAR(d.datum) * 10000 + MONTH(d.datum) * 100 + DAY(d.datum) AS datum_sid,
       d.datum,
       YEAR(d.datum)                   AS jahr,
       QUARTER(d.datum)                AS quartal,
       MONTH(d.datum)                  AS monat,
       DAYOFWEEKISO(d.datum)           AS wochentag,   -- 1 Montag bis 7 Sonntag
       DAYOFWEEKISO(d.datum) IN (6, 7) AS ist_wochenende,
       h.holiday_date IS NOT NULL      AS ist_feiertag_ch,
       h.holiday_name                  AS feiertag
FROM   days d
LEFT JOIN holidays h ON h.holiday_date = d.datum
WHERE  d.datum <= (SELECT last_day FROM bounds);

-- ---------------------------------------------------------------
-- ARBEIT.MART.DIM_KUNDE
-- Grain: eine Zeile je Kunde und Gültigkeitszeitraum.
-- Type 2 für segment. Type 1 für ort und land: Sie ändern sich im
-- Datenbestand nie. Bei ort fehlt der Wert in einzelnen Abzügen (212 Kunden); ein
-- fehlender Wert ist kein Umzug und erzeugt deshalb keine Version.
-- Der Name fehlt absichtlich: Keine Auswertung braucht ihn, und
-- Personendaten bleiben im Core Layer.
-- Erste Version ab erfasst_am, jede neue Version ab dem Tag des Abzugs.
-- Halboffen: gueltig_ab <= Tag < gueltig_bis.
CREATE OR REPLACE SEQUENCE ARBEIT.MART.SEQ_KUNDE START WITH 1 INCREMENT BY 1;

CREATE OR REPLACE TABLE ARBEIT.MART.DIM_KUNDE (
    kunde_sid    NUMBER(38,0) NOT NULL,   -- Surrogate Key
    kunde_id     VARCHAR(16)  NOT NULL,   -- Business Key
    ort          VARCHAR(64),             -- Type 1, letzter bekannter Wert
    land         VARCHAR(64),             -- Type 1
    segment      VARCHAR(16)  NOT NULL,   -- Type 2
    gueltig_ab   DATE         NOT NULL,
    gueltig_bis  DATE         NOT NULL,   -- offenes Ende 9999-12-31
    ist_aktuell  BOOLEAN      NOT NULL
);

-- Unknown Member für Bestellungen, deren Kunde im CRM fehlt
INSERT INTO ARBEIT.MART.DIM_KUNDE
VALUES (-1, 'UNBEKANNT', NULL, NULL, 'UNBEKANNT',
        DATE '1900-01-01', DATE '9999-12-31', TRUE);

-- Je Abzug zwei Durchläufe, immer in dieser Reihenfolge:
--   1. MERGE: geänderte aktuelle Versionen abschliessen, neue Kunden aufnehmen
--   2. INSERT: für die eben abgeschlossenen Kunden die neue Version anlegen
-- Die Quelle ist je Abzug dedupliziert. Mit Dubletten bekommt ein neuer Kunde
-- zwei aktuelle Versionen, oder der MERGE bricht ab.

-- Abzug 15.3.2025 (erster Abzug: alle Kunden sind neu)
MERGE INTO ARBEIT.MART.DIM_KUNDE AS d
USING (SELECT * FROM ARBEIT.CORE.KUNDE_ABZUG WHERE abzug_am = DATE '2025-03-15') AS s
   ON d.kunde_id = s.kunde_id AND d.ist_aktuell
WHEN MATCHED AND d.segment IS DISTINCT FROM s.segment THEN
    UPDATE SET gueltig_bis = s.abzug_am, ist_aktuell = FALSE
WHEN NOT MATCHED THEN
    INSERT (kunde_sid, kunde_id, ort, land, segment, gueltig_ab, gueltig_bis, ist_aktuell)
    VALUES (ARBEIT.MART.SEQ_KUNDE.NEXTVAL, s.kunde_id, s.ort, s.land, s.segment,
            s.erfasst_am, DATE '9999-12-31', TRUE);

INSERT INTO ARBEIT.MART.DIM_KUNDE (kunde_sid, kunde_id, ort, land, segment, gueltig_ab, gueltig_bis, ist_aktuell)
SELECT ARBEIT.MART.SEQ_KUNDE.NEXTVAL, s.kunde_id, s.ort, s.land, s.segment,
       s.abzug_am, DATE '9999-12-31', TRUE
FROM   ARBEIT.CORE.KUNDE_ABZUG s
WHERE  s.abzug_am = DATE '2025-03-15'
  AND  NOT EXISTS (SELECT 1 FROM ARBEIT.MART.DIM_KUNDE d
                   WHERE d.kunde_id = s.kunde_id AND d.ist_aktuell);

-- Abzug 15.7.2025
MERGE INTO ARBEIT.MART.DIM_KUNDE AS d
USING (SELECT * FROM ARBEIT.CORE.KUNDE_ABZUG WHERE abzug_am = DATE '2025-07-15') AS s
   ON d.kunde_id = s.kunde_id AND d.ist_aktuell
WHEN MATCHED AND d.segment IS DISTINCT FROM s.segment THEN
    UPDATE SET gueltig_bis = s.abzug_am, ist_aktuell = FALSE
WHEN NOT MATCHED THEN
    INSERT (kunde_sid, kunde_id, ort, land, segment, gueltig_ab, gueltig_bis, ist_aktuell)
    VALUES (ARBEIT.MART.SEQ_KUNDE.NEXTVAL, s.kunde_id, s.ort, s.land, s.segment,
            s.erfasst_am, DATE '9999-12-31', TRUE);

INSERT INTO ARBEIT.MART.DIM_KUNDE (kunde_sid, kunde_id, ort, land, segment, gueltig_ab, gueltig_bis, ist_aktuell)
SELECT ARBEIT.MART.SEQ_KUNDE.NEXTVAL, s.kunde_id, s.ort, s.land, s.segment,
       s.abzug_am, DATE '9999-12-31', TRUE
FROM   ARBEIT.CORE.KUNDE_ABZUG s
WHERE  s.abzug_am = DATE '2025-07-15'
  AND  NOT EXISTS (SELECT 1 FROM ARBEIT.MART.DIM_KUNDE d
                   WHERE d.kunde_id = s.kunde_id AND d.ist_aktuell);

-- Abzug 15.11.2025
MERGE INTO ARBEIT.MART.DIM_KUNDE AS d
USING (SELECT * FROM ARBEIT.CORE.KUNDE_ABZUG WHERE abzug_am = DATE '2025-11-15') AS s
   ON d.kunde_id = s.kunde_id AND d.ist_aktuell
WHEN MATCHED AND d.segment IS DISTINCT FROM s.segment THEN
    UPDATE SET gueltig_bis = s.abzug_am, ist_aktuell = FALSE
WHEN NOT MATCHED THEN
    INSERT (kunde_sid, kunde_id, ort, land, segment, gueltig_ab, gueltig_bis, ist_aktuell)
    VALUES (ARBEIT.MART.SEQ_KUNDE.NEXTVAL, s.kunde_id, s.ort, s.land, s.segment,
            s.erfasst_am, DATE '9999-12-31', TRUE);

INSERT INTO ARBEIT.MART.DIM_KUNDE (kunde_sid, kunde_id, ort, land, segment, gueltig_ab, gueltig_bis, ist_aktuell)
SELECT ARBEIT.MART.SEQ_KUNDE.NEXTVAL, s.kunde_id, s.ort, s.land, s.segment,
       s.abzug_am, DATE '9999-12-31', TRUE
FROM   ARBEIT.CORE.KUNDE_ABZUG s
WHERE  s.abzug_am = DATE '2025-11-15'
  AND  NOT EXISTS (SELECT 1 FROM ARBEIT.MART.DIM_KUNDE d
                   WHERE d.kunde_id = s.kunde_id AND d.ist_aktuell);

-- Type 1 für ort: alle Versionen erhalten den letzten bekannten Ort
UPDATE ARBEIT.MART.DIM_KUNDE d
SET    ort = s.ort
FROM  (SELECT kunde_id, ort
       FROM   ARBEIT.CORE.KUNDE_ABZUG
       WHERE  ort IS NOT NULL
       QUALIFY ROW_NUMBER() OVER (PARTITION BY kunde_id ORDER BY abzug_am DESC) = 1) s
WHERE  d.kunde_id = s.kunde_id
  AND  d.ort IS DISTINCT FROM s.ort;

-- ---------------------------------------------------------------
-- ARBEIT.MART.DIM_ARTIKEL
-- Grain: eine Zeile je Artikel und Gültigkeitszeitraum.
-- Type 2 für listenpreis. Das Ende einer Version ist der Beginn der nächsten
-- (LEAD); die letzte Version bleibt offen bis 9999-12-31.
CREATE OR REPLACE TABLE ARBEIT.MART.DIM_ARTIKEL (
    artikel_sid  NUMBER(38,0) NOT NULL,   -- Surrogate Key
    artikel_id   VARCHAR(16)  NOT NULL,   -- Business Key
    bezeichnung  VARCHAR(256),            -- Type 1
    marke        VARCHAR(128),            -- Type 1
    kategorie    VARCHAR(64),             -- Type 1, 60 Artikel ohne Kategorie
    abteilung    VARCHAR(16),             -- Type 1
    listenpreis  NUMBER(10,2),            -- Type 2
    gueltig_ab   DATE         NOT NULL,
    gueltig_bis  DATE         NOT NULL,
    ist_aktuell  BOOLEAN      NOT NULL
);

INSERT INTO ARBEIT.MART.DIM_ARTIKEL
VALUES (-1, 'UNBEKANNT', 'UNBEKANNT', 'UNBEKANNT', 'UNBEKANNT', 'UNBEKANNT', NULL,
        DATE '1900-01-01', DATE '9999-12-31', TRUE);

INSERT INTO ARBEIT.MART.DIM_ARTIKEL
WITH versions AS (
    SELECT p.artikel_id, p.listenpreis, p.gueltig_ab,
           LEAD(p.gueltig_ab) OVER (PARTITION BY p.artikel_id ORDER BY p.gueltig_ab) AS next_start
    FROM   ARBEIT.CORE.PREISHISTORIE p
)
SELECT ROW_NUMBER() OVER (ORDER BY v.artikel_id, v.gueltig_ab) AS artikel_sid,
       v.artikel_id, a.bezeichnung, a.marke, a.kategorie, a.abteilung,
       v.listenpreis,
       v.gueltig_ab,
       COALESCE(v.next_start, DATE '9999-12-31') AS gueltig_bis,
       v.next_start IS NULL                      AS ist_aktuell
FROM   versions v
JOIN   ARBEIT.CORE.ARTIKEL a ON a.artikel_id = v.artikel_id;


-- ---------------------------------------------------------------
-- Kontrolle
-- Sätze und aktuelle Sätze je Dimension, Unknown Member eingeschlossen
SELECT 'DIM_DATUM' AS table_name, COUNT(*) AS row_count, COUNT(*) AS current_count
FROM   ARBEIT.MART.DIM_DATUM
UNION ALL
SELECT 'DIM_KUNDE', COUNT(*), SUM(CASE WHEN ist_aktuell THEN 1 ELSE 0 END)
FROM   ARBEIT.MART.DIM_KUNDE
UNION ALL
SELECT 'DIM_ARTIKEL', COUNT(*), SUM(CASE WHEN ist_aktuell THEN 1 ELSE 0 END)
FROM   ARBEIT.MART.DIM_ARTIKEL;
-- erwartet: DIM_DATUM 365, DIM_KUNDE 116'683 und 94'044 aktuell,
-- DIM_ARTIKEL 49'430 und 29'121 aktuell
