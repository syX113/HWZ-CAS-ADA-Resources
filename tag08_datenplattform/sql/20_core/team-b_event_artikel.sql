-- Team B, Sprint 2a: Events zerlegen und deduplizieren, PIM typisieren
-- Format: Lücke im Gerüst | Richtzeit: 30 Minuten | Sozialform: im Team
-- Tipps und Lösung: Lösungen/tag08_datenplattform/sql/20_core/team-b_event_artikel.md
--
-- Objekte           core.event, View core.event_sitzung, core.artikel,
--                   core.preishistorie
-- Grain             je Event (event_id); je Artikel; je Artikel und gueltig_ab
-- Kontrollwert      je Lieferstufe notieren (Abschnitt 6)
-- Ladeschnitt       1.1.2026, 00.00 Uhr Europe/Zurich, als Kennzeichen
--                   ist_vor_ladeschnitt; der Filter folgt in MART
-- Kontext           Rolle TEAM_B, Warehouse WH_TEAM_B
-- Ladelauf          core.event wächst per MERGE aus dem Stream; die Datei nach
--                   jeder Nachlieferung erneut ausführen. PIM: Full Load.
-- Aufgabe           3.1 und 3.3 in sprint-2a_core-layer.md; fünf Lücken

USE DATABASE cas_ada;

-- ---------------------------------------------------------------
-- 1  Events. Die Tabelle entsteht einmal und wächst danach nur.
CREATE TABLE IF NOT EXISTS core.event (
  event_id             VARCHAR,
  besucher_id          VARCHAR,
  kunde_id             VARCHAR,        -- NULL: nicht angemeldet
  sitzung_id           VARCHAR,        -- Session laut Quelle
  zeitpunkt_utc        TIMESTAMP_NTZ,  -- Event Time, UTC wie geliefert
  datum                DATE,           -- Tag in Europe/Zurich
  ist_vor_ladeschnitt  BOOLEAN,
  typ                  VARCHAR,
  artikel_id           VARCHAR,        -- NULL: Event ohne Artikel
  kanal                VARCHAR,
  quelldatei           VARCHAR,
  geladen_am           TIMESTAMP_LTZ
);

-- ---------------------------------------------------------------
-- 2  Neue Zeilen aus dem Stream übernehmen. Ein MERGE, der den Stream liest,
--    setzt dessen Offset weiter: Der nächste Lauf sieht nur Neues.
--    Lücke 1: Nicht angemeldete Besuche liefern kunde_id als leeren Text.
--             Was soll in CORE stehen, und warum?
--    Lücke 2: der Tag in Europe/Zurich
--    Lücke 3: Dubletten innerhalb derselben Lieferung: je welcher Spalte
--             genau eine Zeile behalten?
--    Lücke 4: Dubletten gegenüber früheren Lieferungen: Bedingung des MERGE
MERGE INTO core.event t
USING (
  WITH new_rows AS (
    SELECT satz:event_id::VARCHAR                         AS event_id,
           satz:besucher_id::VARCHAR                      AS besucher_id,
           /* Lücke 1 */                                  AS kunde_id,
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
         /* Lücke 2 */                                                     AS datum,
         CONVERT_TIMEZONE('UTC', 'Europe/Zurich', n.zeitpunkt_utc)
           < '2026-01-01 00:00:00'::TIMESTAMP_NTZ                          AS ist_vor_ladeschnitt
  FROM new_rows n
  QUALIFY ROW_NUMBER() OVER (PARTITION BY /* Lücke 3 */
                             ORDER BY n.geladen_am, n.quelldatei, n.zeilennummer) = 1
) s
ON /* Lücke 4 */
WHEN NOT MATCHED THEN INSERT
  (event_id, besucher_id, kunde_id, sitzung_id, zeitpunkt_utc, datum, ist_vor_ladeschnitt,
   typ, artikel_id, kanal, quelldatei, geladen_am)
VALUES
  (s.event_id, s.besucher_id, s.kunde_id, s.sitzung_id, s.zeitpunkt_utc, s.datum,
   s.ist_vor_ladeschnitt, s.typ, s.artikel_id, s.kanal, s.quelldatei, s.geladen_am);

-- ---------------------------------------------------------------
-- 3  Sessions nach der Regel aus Tag 7: Eine neue Session beginnt nach mehr
--    als 30 Minuten ohne Event desselben Besuchers.
--    Lücke 5: die Grenze in Sekunden
CREATE OR REPLACE VIEW core.event_sitzung AS
WITH gaps AS (
  SELECT event_id, besucher_id, zeitpunkt_utc, ist_vor_ladeschnitt,
         IFF(DATEDIFF('second',
                      LAG(zeitpunkt_utc) OVER (PARTITION BY besucher_id ORDER BY zeitpunkt_utc, event_id),
                      zeitpunkt_utc) <= /* Lücke 5 */, 0, 1) AS new_session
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
-- 6  Kontrolle je Lieferstufe: nach jedem Lauf eine Zeile in einer Tabelle
--    notieren (Erstlieferung, Nachlieferung 1, 2, 3). Vorhersage vor dem Lauf
--    nach Nachlieferung 1: Die Datei hat 3'980 Zeilen. Wächst core.event um
--    3'980, um weniger oder um mehr?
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
