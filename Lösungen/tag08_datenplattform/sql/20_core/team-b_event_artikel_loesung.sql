-- Lösung: Team B, Sprint 2a: Events zerlegen und deduplizieren, PIM typisieren
-- Format: Lücke im Gerüst | Richtzeit: 30 Minuten | Sozialform: im Team
-- Aufgabe: tag08_datenplattform/sql/20_core/team-b_event_artikel.sql | Tipps und Begründung: Lösungen/tag08_datenplattform/sql/20_core/team-b_event_artikel.md
--
-- Objekte           core.event, View core.event_sitzung, core.artikel,
--                   core.preishistorie
-- Grain             je Event (event_id); je Artikel; je Artikel und gueltig_ab
-- Kontrollwert      core.event nach Lieferstufe: 818'607, 822'067, 825'447,
--                   828'657; davon vor dem Ladeschnitt 818'515, 821'915,
--                   825'215, 828'315. Sessions (30 Minuten): 205'672, 205'794,
--                   205'941, 206'073. Artikel 29'120, Preisstände 49'429
-- Ladeschnitt       1.1.2026, 00.00 Uhr Europe/Zurich, als Kennzeichen
--                   ist_vor_ladeschnitt; der Filter folgt in MART
-- Kontext           Rolle TEAM_B, Warehouse WH_TEAM_B
-- Ladelauf          core.event wächst per MERGE aus dem Stream; die Datei nach
--                   jeder Nachlieferung erneut ausführen. PIM: Full Load.

USE DATABASE cas_ada;

-- ---------------------------------------------------------------
-- 1  Events. Die Tabelle entsteht einmal und wächst danach nur.
CREATE TABLE IF NOT EXISTS core.event (
  event_id             VARCHAR,
  besucher_id          VARCHAR,
  kunde_id             VARCHAR,        -- NULL: nicht angemeldet
  sitzung_id           VARCHAR,        -- Session laut Quelle
  zeitpunkt_utc        TIMESTAMP_NTZ,  -- Event Time, UTC wie geliefert
  datum                DATE,           -- Tag in Europe/Zurich (Festlegung Teil 1)
  ist_vor_ladeschnitt  BOOLEAN,
  typ                  VARCHAR,
  artikel_id           VARCHAR,        -- NULL: Event ohne Artikel
  kanal                VARCHAR,
  quelldatei           VARCHAR,
  geladen_am           TIMESTAMP_LTZ
);

-- ---------------------------------------------------------------
-- 2  Neue Zeilen aus dem Stream übernehmen. Der Stream liefert nur, was seit
--    dem letzten erfolgreichen Verbrauch hinzugekommen ist; ein MERGE, der ihn
--    liest, setzt den Offset weiter.
--    Dubletten: innerhalb der Lieferung per QUALIFY, gegenüber früheren
--    Lieferungen per MERGE auf event_id. Leere Texte werden NULL.
MERGE INTO core.event t
USING (
  WITH new_rows AS (
    SELECT satz:event_id::VARCHAR                         AS event_id,
           satz:besucher_id::VARCHAR                      AS besucher_id,
           NULLIF(satz:kunde_id::VARCHAR, '')             AS kunde_id,
           satz:sitzung_id::VARCHAR                       AS sitzung_id,
           TO_TIMESTAMP_NTZ(satz:zeitpunkt_utc::VARCHAR,
                            'YYYY-MM-DD"T"HH24:MI:SS"Z"') AS zeitpunkt_utc,
           satz:typ::VARCHAR                              AS typ,
           NULLIF(satz:artikel_id::VARCHAR, '')           AS artikel_id,
           satz:kanal::VARCHAR                            AS kanal,
           quelldatei, zeilennummer, geladen_am
    FROM raw_web.event_neu
  )
  SELECT n.*,
         TO_DATE(CONVERT_TIMEZONE('UTC', 'Europe/Zurich', n.zeitpunkt_utc)) AS datum,
         CONVERT_TIMEZONE('UTC', 'Europe/Zurich', n.zeitpunkt_utc)
           < '2026-01-01 00:00:00'::TIMESTAMP_NTZ                          AS ist_vor_ladeschnitt
  FROM new_rows n
  QUALIFY ROW_NUMBER() OVER (PARTITION BY n.event_id
                             ORDER BY n.geladen_am, n.quelldatei, n.zeilennummer) = 1
) s
ON t.event_id = s.event_id
WHEN NOT MATCHED THEN INSERT
  (event_id, besucher_id, kunde_id, sitzung_id, zeitpunkt_utc, datum, ist_vor_ladeschnitt,
   typ, artikel_id, kanal, quelldatei, geladen_am)
VALUES
  (s.event_id, s.besucher_id, s.kunde_id, s.sitzung_id, s.zeitpunkt_utc, s.datum,
   s.ist_vor_ladeschnitt, s.typ, s.artikel_id, s.kanal, s.quelldatei, s.geladen_am);

-- ---------------------------------------------------------------
-- 3  Sessions nach der 30-Minuten-Regel (Tag 7). Eine View rechnet bei jeder
--    Query neu; ein nachgetragenes Event kann zwei Sessions verbinden.
CREATE OR REPLACE VIEW core.event_sitzung AS
WITH gaps AS (
  SELECT event_id, besucher_id, zeitpunkt_utc, ist_vor_ladeschnitt,
         IFF(DATEDIFF('second',
                      LAG(zeitpunkt_utc) OVER (PARTITION BY besucher_id ORDER BY zeitpunkt_utc, event_id),
                      zeitpunkt_utc) <= 1800, 0, 1) AS new_session
  FROM core.event
)
SELECT event_id, besucher_id, zeitpunkt_utc, ist_vor_ladeschnitt, new_session,
       besucher_id || '-' || SUM(new_session) OVER (
         PARTITION BY besucher_id ORDER BY zeitpunkt_utc, event_id
         ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS sitzung_abgeleitet
FROM gaps;

-- ---------------------------------------------------------------
-- 4  PIM: Artikelstamm und Preishistorie typisieren (Vollabzug, Full Load)
CREATE OR REPLACE TABLE core.artikel AS
SELECT artikel_id, bezeichnung, marke, kategorie, abteilung,
       CAST(listenpreis AS NUMBER(10, 2))    AS listenpreis,
       CAST(einstandspreis AS NUMBER(12, 4)) AS einstandspreis,
       sku, lager_id
FROM raw_pim.artikel;

CREATE OR REPLACE TABLE core.preishistorie AS
SELECT artikel_id,
       TO_DATE(gueltig_ab)                AS gueltig_ab,
       CAST(listenpreis AS NUMBER(10, 2)) AS listenpreis
FROM raw_pim.preishistorie;

-- ---------------------------------------------------------------
-- 5  Governance-Angaben
COMMENT ON TABLE core.event IS $$
owner:            Team B
classification:   vertraulich
source_lineage:   raw_web.event über Stream raw_web.event_neu
contract_version: 1.0
freshness_slo:    neue Events innert 15 Minuten nach Ankunft
$$;
COMMENT ON VIEW core.event_sitzung IS $$
Sessions nach der Regel aus Tag 7: neu nach mehr als 30 Minuten ohne Event
desselben Besuchers. Die sitzung_id der Quelle zählt anders.
owner:            Team B
classification:   vertraulich
source_lineage:   core.event
contract_version: 1.0
freshness_slo:    wie core.event
$$;
COMMENT ON TABLE core.artikel IS $$
owner:            Team B
classification:   intern
source_lineage:   raw_pim.artikel
contract_version: 1.0
freshness_slo:    verfügbar bis 03.00 des Folgetags
$$;
COMMENT ON TABLE core.preishistorie IS $$
owner:            Team B
classification:   intern
source_lineage:   raw_pim.preishistorie
contract_version: 1.0
freshness_slo:    verfügbar bis 03.00 des Folgetags
$$;

-- ---------------------------------------------------------------
-- 6  Kontrolle je Lieferstufe. Erwartet nach der Erstlieferung:
--    818'607 / 818'607 / 818'515 / 205'672 / 183'740
SELECT (SELECT COUNT(*) FROM raw_web.event)                                AS raw_rows,
       (SELECT COUNT(*) FROM core.event)                                   AS core_rows,
       (SELECT COUNT_IF(ist_vor_ladeschnitt) FROM core.event)              AS rows_in_fiscal_year,
       (SELECT SUM(new_session) FROM core.event_sitzung
         WHERE ist_vor_ladeschnitt)                                        AS sessions_30_min,
       (SELECT COUNT(DISTINCT sitzung_id) FROM core.event
         WHERE ist_vor_ladeschnitt)                                        AS sessions_source;

-- Assertion: event_id eindeutig (0)
SELECT COUNT(*) - COUNT(DISTINCT event_id) AS duplicate_keys FROM core.event;

-- Der Stream ist nach dem MERGE leer, bis neue Dateien geladen werden
SELECT SYSTEM$STREAM_HAS_DATA('raw_web.event_neu') AS stream_has_data;

-- Erweiterung: den MERGE als Folgetask des Ladetasks automatisieren.
-- Tasks eines Graphen liegen im selben Schema; der Wurzeltask wird dafür kurz
-- angehalten.
-- ALTER TASK raw_web.t_laden SUSPEND;
-- CREATE OR REPLACE TASK raw_web.t_kern
--   WAREHOUSE = wh_team_b
--   AFTER raw_web.t_laden
--   WHEN SYSTEM$STREAM_HAS_DATA('raw_web.event_neu')
-- AS
--   MERGE INTO core.event t USING (...) s ...;     -- derselbe MERGE wie oben
-- ALTER TASK raw_web.t_kern RESUME;
-- ALTER TASK raw_web.t_laden RESUME;
