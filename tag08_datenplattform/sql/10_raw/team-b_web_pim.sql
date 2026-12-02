-- Team B, Sprint 1: PIM laden, Event Stream laden und laufend nachladen
-- Format: Lücke im Gerüst | Richtzeit: 40 Minuten | Sozialform: im Team
-- Tipps und Lösung: Lösungen/tag08_datenplattform/sql/10_raw/team-b_web_pim.md
--
-- Objekte           raw_pim.artikel, raw_pim.preishistorie, raw_web.event,
--                   Stream raw_web.event_neu, Task raw_web.t_laden
-- Grain             eine Zeile je Zeile der Lieferdatei
-- Kontrollwert      Zeilen der Dateien in der Landing Zone; raw_web.event wächst
--                   mit jeder Nachlieferung
-- Ladeschnitt       1.1.2026, 00.00 Uhr Europe/Zurich
-- Kontext           Rolle TEAM_B, Warehouse WH_TEAM_B
-- Aufgabe           2.1 in sprint-1_raw-layer.md; vier Lücken

USE DATABASE cas_ada;

-- ---------------------------------------------------------------
-- 1  PIM: Artikelstamm und Preishistorie, Text wie geliefert
CREATE TABLE IF NOT EXISTS raw_pim.artikel (
  artikel_id VARCHAR, bezeichnung VARCHAR, marke VARCHAR, kategorie VARCHAR, abteilung VARCHAR,
  listenpreis VARCHAR, einstandspreis VARCHAR, sku VARCHAR, lager_id VARCHAR,
  quelldatei VARCHAR, zeilennummer NUMBER, geladen_am TIMESTAMP_LTZ
);
CREATE TABLE IF NOT EXISTS raw_pim.preishistorie (
  artikel_id VARCHAR, gueltig_ab VARCHAR, listenpreis VARCHAR,
  quelldatei VARCHAR, zeilennummer NUMBER, geladen_am TIMESTAMP_LTZ
);
COPY INTO raw_pim.artikel
FROM (SELECT $1, $2, $3, $4, $5, $6, $7, $8, $9,
             METADATA$FILENAME, METADATA$FILE_ROW_NUMBER, METADATA$START_SCAN_TIME
      FROM @plattform.landezone/pim/artikel.csv)
FILE_FORMAT = (FORMAT_NAME = 'plattform.ff_csv')
ON_ERROR = ABORT_STATEMENT;
COPY INTO raw_pim.preishistorie
FROM (SELECT $1, $2, $3,
             METADATA$FILENAME, METADATA$FILE_ROW_NUMBER, METADATA$START_SCAN_TIME
      FROM @plattform.landezone/pim/preishistorie.csv)
FILE_FORMAT = (FORMAT_NAME = 'plattform.ff_csv')
ON_ERROR = ABORT_STATEMENT;

-- ---------------------------------------------------------------
-- 2  Event Stream. Lücke 1: Bringen Sie die drei Blöcke 2a, 2b und 2c in die
--    richtige Reihenfolge (Aufgabe 1.6). Was sieht der Stream, wenn er erst
--    nach dem ersten COPY entsteht?

-- ---------------------------------------------------------------
-- 2a  Landen: nur Dateien, die noch nicht geladen sind
COPY INTO raw_web.event
FROM (SELECT $1, METADATA$FILENAME, METADATA$FILE_ROW_NUMBER, METADATA$START_SCAN_TIME
      FROM @plattform.landezone/web/)
FILE_FORMAT = (FORMAT_NAME = 'plattform.ff_json')
PATTERN = '.*[.]jsonl[.]gz'
ON_ERROR = ABORT_STATEMENT;

-- ---------------------------------------------------------------
-- 2b  Stream: speichert keine Daten, nur einen Offset.
--     Lücke 2: Genügt APPEND_ONLY = TRUE? Was geschieht im Raw Layer
--     ausser Einfügen?
CREATE STREAM IF NOT EXISTS raw_web.event_neu ON TABLE raw_web.event APPEND_ONLY = /* Lücke 2 */;

-- ---------------------------------------------------------------
-- 2c  Tabelle: das JSON-Dokument unverändert in einer Spalte
CREATE TABLE IF NOT EXISTS raw_web.event (
  satz          VARIANT,
  quelldatei    VARCHAR,
  zeilennummer  NUMBER,
  geladen_am    TIMESTAMP_LTZ
);

-- ---------------------------------------------------------------
-- 3  Wiederholen: derselbe COPY in einem festen Takt.
--    Lücke 3: Welcher Takt passt zur Zusage «neue Dateien innert 10 Minuten
--    geladen», und welcher Befehl fehlt, damit der Task überhaupt läuft?
CREATE OR REPLACE TASK raw_web.t_laden
  WAREHOUSE = wh_team_b
  SCHEDULE = /* Lücke 3 */
AS
  COPY INTO raw_web.event
  FROM (SELECT $1, METADATA$FILENAME, METADATA$FILE_ROW_NUMBER, METADATA$START_SCAN_TIME
        FROM @plattform.landezone/web/)
  FILE_FORMAT = (FORMAT_NAME = 'plattform.ff_json')
  PATTERN = '.*[.]jsonl[.]gz'
  ON_ERROR = ABORT_STATEMENT;
/* Lücke 3: fehlender Befehl */
-- am Ende des Kurstags: ALTER TASK raw_web.t_laden SUSPEND;

-- ---------------------------------------------------------------
-- 4  Governance-Angaben
--    Lücke 4: classification des Event Streams. Was steht in einem Event
--    ausser Artikel und Kanal? Eine Zeile ansehen:
--    SELECT satz FROM raw_web.event LIMIT 3;
COMMENT ON TABLE raw_pim.artikel IS $$
owner:            Team B
classification:   intern
source_lineage:   @plattform.landezone/pim/artikel.csv
contract_version: 1.0
freshness_slo:    Vollabzug täglich, verfügbar ab 02.00
$$;
COMMENT ON TABLE raw_pim.preishistorie IS $$
owner:            Team B
classification:   intern
source_lineage:   @plattform.landezone/pim/preishistorie.csv
contract_version: 1.0
freshness_slo:    Vollabzug täglich, verfügbar ab 02.00
$$;
COMMENT ON TABLE raw_web.event IS $$
owner:            Team B
classification:   /* Lücke 4 */
source_lineage:   @plattform.landezone/web/ (73 Micro-Batches, Nachlieferungen)
contract_version: 1.0
freshness_slo:    neue Dateien innert 10 Minuten geladen
$$;

-- ---------------------------------------------------------------
-- 5  Kontrolle
SELECT (SELECT COUNT(*) FROM raw_pim.artikel)                    AS articles,
       (SELECT COUNT(*) FROM raw_pim.preishistorie)              AS prices,
       (SELECT COUNT(*) FROM raw_web.event)                      AS events,
       (SELECT COUNT(DISTINCT quelldatei) FROM raw_web.event)    AS files;

-- Was hat der Task geladen? Eine Zeile je Lieferung: die Erstlieferung
-- zusammengefasst, jede Nachlieferung einzeln. Wann erscheint die
-- Nachlieferung von 10.30 Uhr, und mit wie vielen Zeilen?
SELECT IFF(quelldatei LIKE 'web/erstlieferung/%', 'web/erstlieferung/', quelldatei) AS delivery,
       MIN(geladen_am)             AS first_loaded,
       COUNT(*)                    AS row_count,
       COUNT(DISTINCT quelldatei)  AS files
FROM raw_web.event
GROUP BY 1
ORDER BY 2;

-- Läufe des Tasks und ihr Ergebnis
SELECT name, state, scheduled_time, completed_time, error_message
FROM TABLE(INFORMATION_SCHEMA.TASK_HISTORY(TASK_NAME => 'T_LADEN'))
ORDER BY scheduled_time DESC
LIMIT 10;

-- Schema on Read: Vorhersage vor dem Ausführen. Wie viele Werte liefern die
-- beiden Spalten? Und was meldet Snowflake bei der falsch geschriebenen?
SELECT COUNT(*)                          AS row_count,
       COUNT(satz:typ::VARCHAR)          AS typ_filled,
       COUNT(satz:Typ::VARCHAR)          AS typ_misspelled
FROM raw_web.event;
