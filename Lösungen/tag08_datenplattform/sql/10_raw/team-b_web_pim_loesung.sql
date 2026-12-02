-- Lösung: Team B, Sprint 1: PIM laden, Event Stream laden und laufend nachladen
-- Format: Lücke im Gerüst | Richtzeit: 40 Minuten | Sozialform: im Team
-- Aufgabe: tag08_datenplattform/sql/10_raw/team-b_web_pim.sql | Tipps und Begründung: Lösungen/tag08_datenplattform/sql/10_raw/team-b_web_pim.md
--
-- Objekte           raw_pim.artikel, raw_pim.preishistorie, raw_web.event,
--                   Stream raw_web.event_neu, Task raw_web.t_laden
-- Grain             eine Zeile je Zeile der Lieferdatei
-- Kontrollwert      29'120, 49'429; raw_web.event 818'607 um 10.00 Uhr,
--                   822'587 nach Nachlieferung 1, 826'457 nach 2, 830'157 nach 3
-- Ladeschnitt       1.1.2026, 00.00 Uhr Europe/Zurich
-- Kontext           Rolle TEAM_B, Warehouse WH_TEAM_B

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
-- 2  Event Stream: die Reihenfolge entscheidet.
--    Tabelle, dann Stream, dann erster COPY: So erscheint schon die
--    Erstlieferung im Stream. Ein Stream, der nach dem ersten COPY entsteht,
--    sieht nur, was danach hinzukommt.
CREATE TABLE IF NOT EXISTS raw_web.event (
  satz          VARIANT,          -- JSON-Dokument unverändert
  quelldatei    VARCHAR,
  zeilennummer  NUMBER,
  geladen_am    TIMESTAMP_LTZ
);

-- Der Stream speichert keine Daten, nur einen Offset. APPEND_ONLY genügt,
-- weil der Raw Layer nur wächst.
CREATE STREAM IF NOT EXISTS raw_web.event_neu ON TABLE raw_web.event APPEND_ONLY = TRUE;

-- Landen: nur Dateien, die noch nicht geladen sind (Load-Metadaten, 64 Tage)
COPY INTO raw_web.event
FROM (SELECT $1, METADATA$FILENAME, METADATA$FILE_ROW_NUMBER, METADATA$START_SCAN_TIME
      FROM @plattform.landezone/web/)
FILE_FORMAT = (FORMAT_NAME = 'plattform.ff_json')
PATTERN = '.*[.]jsonl[.]gz'
ON_ERROR = ABORT_STATEMENT;

-- Wiederholen: derselbe COPY alle fünf Minuten. Neue Tasks sind angehalten.
CREATE OR REPLACE TASK raw_web.t_laden
  WAREHOUSE = wh_team_b
  SCHEDULE = '5 MINUTES'
AS
  COPY INTO raw_web.event
  FROM (SELECT $1, METADATA$FILENAME, METADATA$FILE_ROW_NUMBER, METADATA$START_SCAN_TIME
        FROM @plattform.landezone/web/)
  FILE_FORMAT = (FORMAT_NAME = 'plattform.ff_json')
  PATTERN = '.*[.]jsonl[.]gz'
  ON_ERROR = ABORT_STATEMENT;
ALTER TASK raw_web.t_laden RESUME;
-- am Ende des Kurstags: ALTER TASK raw_web.t_laden SUSPEND;
-- Jeder Lauf startet das Warehouse, abgerechnet werden mindestens 60 Sekunden.

-- ---------------------------------------------------------------
-- 3  Governance-Angaben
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
classification:   vertraulich
source_lineage:   @plattform.landezone/web/ (73 Micro-Batches, Nachlieferungen)
contract_version: 1.0
freshness_slo:    neue Dateien innert 10 Minuten geladen
$$;

-- ---------------------------------------------------------------
-- 4  Kontrolle
SELECT (SELECT COUNT(*) FROM raw_pim.artikel)       AS articles,       -- 29'120
       (SELECT COUNT(*) FROM raw_pim.preishistorie) AS prices,         -- 49'429
       (SELECT COUNT(*) FROM raw_web.event)         AS events,         -- 818'607 um 10.00
       (SELECT COUNT(DISTINCT quelldatei) FROM raw_web.event) AS files; -- 73 um 10.00

-- Was hat der Task geladen? Eine Zeile je Lieferung. Erwartet: Erstlieferung
-- 818'607 Zeilen aus 73 Dateien; Nachlieferungen 3'980, 3'870 und 3'700
-- Zeilen, je wenige Minuten nach 10.30, 12.30 und 14.30 Uhr geladen.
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

-- Schema on Read: Feldnamen unterscheiden Gross- und Kleinschreibung.
-- satz:Typ liefert NULL ohne Fehlermeldung; der Füllgrad deckt das auf.
SELECT COUNT(*)                          AS row_count,
       COUNT(satz:typ::VARCHAR)          AS typ_filled,       -- gleich row_count
       COUNT(satz:Typ::VARCHAR)          AS typ_misspelled    -- 0
FROM raw_web.event;
