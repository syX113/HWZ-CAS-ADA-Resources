-- Kalender und Kanäle bereitstellen
-- Plattform-Team, vor Sprint 1, Rolle ACCOUNTADMIN
--
-- Lädt die Referenzdaten des Plattform-Teams und baut die beiden Dimensionen,
-- die vor Sprint 1 vorliegen: mart.dim_datum und mart.dim_kanal.
-- Wiederholbar: bestehende Sätze behalten ihren Surrogate Key.

USE ROLE ACCOUNTADMIN;
USE WAREHOUSE CAS_WH;
USE DATABASE cas_ada;

-- ---------------------------------------------------------------
-- 1  Referenzdaten unverändert laden
CREATE TABLE IF NOT EXISTS raw_referenz.kanal (
  kanal_id VARCHAR, gefuehrt_von VARCHAR, bezeichnung VARCHAR,
  quelldatei VARCHAR, zeilennummer NUMBER, geladen_am TIMESTAMP_LTZ);
COPY INTO raw_referenz.kanal
FROM (SELECT $1, $2, $3, METADATA$FILENAME, METADATA$FILE_ROW_NUMBER, METADATA$START_SCAN_TIME
      FROM @plattform.landezone/referenz/kanal.csv)
FILE_FORMAT = (FORMAT_NAME = 'plattform.ff_csv')
ON_ERROR = ABORT_STATEMENT;

-- Antwort von Nager.Date: ein JSON-Array, ein Satz je Feiertag
CREATE TABLE IF NOT EXISTS raw_referenz.feiertag (
  satz VARIANT, quelldatei VARCHAR, zeilennummer NUMBER, geladen_am TIMESTAMP_LTZ);
COPY INTO raw_referenz.feiertag
FROM (SELECT $1, METADATA$FILENAME, METADATA$FILE_ROW_NUMBER, METADATA$START_SCAN_TIME
      FROM @plattform.landezone/referenz/feiertage_ch_2025.json)
FILE_FORMAT = (FORMAT_NAME = 'plattform.ff_json_array')
ON_ERROR = ABORT_STATEMENT;

COMMENT ON TABLE raw_referenz.kanal IS $$
owner:            Plattform-Team
classification:   intern
source_lineage:   @plattform.landezone/referenz/kanal.csv
contract_version: 1.0
freshness_slo:    einmalig vor dem Kurstag
$$;
COMMENT ON TABLE raw_referenz.feiertag IS $$
owner:            Plattform-Team
classification:   öffentlich
source_lineage:   @plattform.landezone/referenz/feiertage_ch_2025.json (Nager.Date)
contract_version: 1.0
freshness_slo:    einmalig vor dem Kurstag
$$;

-- ---------------------------------------------------------------
-- 2  dim_datum: 365 Tage des Geschäftsjahres, Key JJJJMMTT wie an Tag 7.
--    Ausnahme von der Sequenz: Der Kalender ändert sich nicht, der lesbare
--    Key bleibt stabil.
CREATE TABLE IF NOT EXISTS mart.dim_datum (
  datum_sid        NUMBER(8, 0),
  datum            DATE,
  jahr             NUMBER(4, 0),
  quartal          NUMBER(1, 0),
  monat            NUMBER(2, 0),
  wochentag        NUMBER(1, 0),    -- 1 Montag bis 7 Sonntag
  ist_wochenende   BOOLEAN,
  ist_feiertag_ch  BOOLEAN,         -- landesweite Feiertage laut Nager.Date
  feiertag         VARCHAR
);

MERGE INTO mart.dim_datum t
USING (
  WITH days AS (
    SELECT DATEADD(day, ROW_NUMBER() OVER (ORDER BY SEQ4()) - 1, DATE '2025-01-01') AS datum
    FROM TABLE(GENERATOR(ROWCOUNT => 365))
  ), holidays AS (
    SELECT satz:date::DATE AS datum, satz:localName::VARCHAR AS feiertag
    FROM raw_referenz.feiertag
    WHERE satz:global::BOOLEAN
  )
  SELECT YEAR(d.datum) * 10000 + MONTH(d.datum) * 100 + DAY(d.datum) AS datum_sid,
         d.datum,
         YEAR(d.datum)                 AS jahr,
         QUARTER(d.datum)              AS quartal,
         MONTH(d.datum)                AS monat,
         DAYOFWEEKISO(d.datum)         AS wochentag,
         DAYOFWEEKISO(d.datum) >= 6    AS ist_wochenende,
         h.datum IS NOT NULL           AS ist_feiertag_ch,
         h.feiertag
  FROM days d
  LEFT JOIN holidays h ON h.datum = d.datum
) s
ON t.datum_sid = s.datum_sid
WHEN NOT MATCHED THEN INSERT
  (datum_sid, datum, jahr, quartal, monat, wochentag, ist_wochenende, ist_feiertag_ch, feiertag)
VALUES
  (s.datum_sid, s.datum, s.jahr, s.quartal, s.monat, s.wochentag, s.ist_wochenende,
   s.ist_feiertag_ch, s.feiertag);

COMMENT ON TABLE mart.dim_datum IS $$
owner:            Plattform-Team
classification:   öffentlich
source_lineage:   raw_referenz.feiertag
contract_version: 1.0
freshness_slo:    einmalig vor dem Kurstag
grain:            eine Zeile je Kalendertag 2025, Kontrollwert 365 Sätze
$$;

-- ---------------------------------------------------------------
-- 3  dim_kanal: je Rohwert eine Zeile, damit die Herkunft sichtbar bleibt,
--    dazu der Platzhalter -1. Die Bezeichnung ist der fachliche Beschluss.
CREATE SEQUENCE IF NOT EXISTS mart.seq_kanal START WITH 1 INCREMENT BY 1;
CREATE TABLE IF NOT EXISTS mart.dim_kanal (
  kanal_sid     NUMBER DEFAULT mart.seq_kanal.NEXTVAL,
  kanal_id      VARCHAR,        -- Rohwert wie geliefert: Search, Adwords, ...
  gefuehrt_von  VARCHAR,        -- Shop, Web-Tracking oder beide
  bezeichnung   VARCHAR         -- Berichtsbezeichnung, z. B. Bezahlte Suche
);

MERGE INTO mart.dim_kanal t
USING (SELECT -1 AS kanal_sid, 'UNBEKANNT' AS kanal_id, 'UNBEKANNT' AS gefuehrt_von,
              'UNBEKANNT' AS bezeichnung) s
ON t.kanal_sid = s.kanal_sid
WHEN NOT MATCHED THEN INSERT (kanal_sid, kanal_id, gefuehrt_von, bezeichnung)
  VALUES (s.kanal_sid, s.kanal_id, s.gefuehrt_von, s.bezeichnung);

MERGE INTO mart.dim_kanal t
USING (SELECT kanal_id, gefuehrt_von, bezeichnung FROM raw_referenz.kanal) s
ON t.kanal_id = s.kanal_id
WHEN MATCHED THEN UPDATE SET gefuehrt_von = s.gefuehrt_von, bezeichnung = s.bezeichnung
WHEN NOT MATCHED THEN INSERT (kanal_id, gefuehrt_von, bezeichnung)
  VALUES (s.kanal_id, s.gefuehrt_von, s.bezeichnung);

COMMENT ON TABLE mart.dim_kanal IS $$
owner:            Plattform-Team
classification:   intern
source_lineage:   raw_referenz.kanal
contract_version: 1.0
freshness_slo:    einmalig vor dem Kurstag
grain:            eine Zeile je Rohwert des Kanals, Kontrollwert 8 Sätze mit Platzhalter
$$;

-- Kontrolle: 365 Tage, davon 4 landesweite Feiertage; 8 Kanäle mit Platzhalter
SELECT 'dim_datum' AS object_name, COUNT(*) AS row_count, COUNT_IF(ist_feiertag_ch) AS holidays
FROM mart.dim_datum
UNION ALL
SELECT 'dim_kanal', COUNT(*), NULL FROM mart.dim_kanal;
