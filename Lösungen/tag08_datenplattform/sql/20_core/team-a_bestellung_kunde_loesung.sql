-- Lösung: Team A, Sprint 2a: Bestellungen, Positionen und Kundenabzüge typisieren
-- Format: Lücke im Gerüst | Richtzeit: 30 Minuten | Sozialform: im Team
-- Aufgabe: tag08_datenplattform/sql/20_core/team-a_bestellung_kunde.sql | Tipps und Begründung: Lösungen/tag08_datenplattform/sql/20_core/team-a_bestellung_kunde.md
--
-- Objekte           core.bestellung, core.bestellposition, core.kunde_abzug
-- Grain             je Bestellung; je Bestellposition; je Kunde und Abzug
-- Kontrollwert      58'110 Bestellungen; 84'310 Positionen, davon 71'633 gültig
--                   mit 4'299'423.38 CHF; 262'764 Abzugszeilen zu 94'043 Kunden
-- Ladeschnitt       1.1.2026, 00.00 Uhr Europe/Zurich (wirkt erst in MART)
-- Kontext           Rolle TEAM_A, Warehouse WH_TEAM_A
-- Ladelauf          Full Load aus RAW: jeder Lauf ersetzt die Tabellen ganz

USE DATABASE cas_ada;

-- ---------------------------------------------------------------
-- 1  Bestellung. bestelldatum ist Lokalzeit Europe/Zurich (Festlegung Teil 1).
--    bestelltag ist der Tag für Kalender und Gültigkeitszeiträume wie an Tag 7;
--    bestellzeit_utc ist derselbe Zeitpunkt in der Zeitzone des Event Streams.
--    25 Bestellungen ohne Status gelten als nicht storniert.
CREATE OR REPLACE TABLE core.bestellung AS
SELECT bestell_id,
       kunde_id,
       TO_TIMESTAMP_NTZ(bestelldatum)                                          AS bestelldatum,
       CONVERT_TIMEZONE('Europe/Zurich', 'UTC', TO_TIMESTAMP_NTZ(bestelldatum)) AS bestellzeit_utc,
       TO_DATE(TO_TIMESTAMP_NTZ(bestelldatum))                                 AS bestelltag,
       status,
       COALESCE(status = 'storniert', FALSE)                                   AS ist_storniert,
       kanal,
       CAST(anzahl_artikel AS INTEGER)                                         AS anzahl_artikel,
       quelldatei
FROM raw_shop.bestellung;

-- ---------------------------------------------------------------
-- 2  Positionen. Zwölf Preise mit Dezimalkomma werden umgeschrieben, nicht
--    verworfen (Beschluss: Verwerfen kostet 985.52 CHF Umsatz). Die 141
--    Positionen ohne Bestellkopf bleiben erhalten und werden gekennzeichnet.
CREATE OR REPLACE TABLE core.bestellposition AS
SELECT p.bestell_id,
       CAST(p.position_nr AS INTEGER)                                          AS position_nr,
       p.artikel_id,
       CAST(p.menge AS INTEGER)                                                AS menge,
       CAST(REPLACE(p.einzelpreis, ',', '.') AS NUMBER(12, 2))                 AS einzelpreis,
       p.einzelpreis LIKE '%,%'                                                AS hatte_komma,
       CAST(p.menge AS INTEGER) * CAST(REPLACE(p.einzelpreis, ',', '.') AS NUMBER(12, 2)) AS umsatz,
       p.status,
       b.bestell_id IS NOT NULL                                                AS hat_bestellung,
       b.bestell_id IS NOT NULL AND NOT b.ist_storniert                        AS ist_gueltig,
       p.quelldatei
FROM raw_shop.bestellposition p
LEFT JOIN core.bestellung b ON b.bestell_id = p.bestell_id;

-- ---------------------------------------------------------------
-- 3  Kundenabzüge. Je Abzug eine Zeile je Kunde: Die 37, 38 und 39 Dubletten
--    tragen den Namen in Grossbuchstaben; behalten wird die normale Schreibweise.
--    Der Text 'nan' ist kein Ort. Zwei Länder kommen in zwei Schreibweisen vor
--    (16 Schreibweisen, 14 Länder).
CREATE OR REPLACE TABLE core.kunde_abzug AS
SELECT TO_DATE(REGEXP_SUBSTR(quelldatei, '[0-9]{4}-[0-9]{2}-[0-9]{2}')) AS abzug_am,
       kunde_id,
       name,
       email,
       CAST(alter_jahre AS INTEGER)                  AS alter_jahre,
       geschlecht,
       NULLIF(ort, 'nan')                            AS ort,
       plz,
       region,
       CASE land WHEN 'Deutschland' THEN 'Germany'
                 WHEN 'España'      THEN 'Spain'
                 ELSE land END                       AS land,
       akquisitionskanal,
       segment,
       TO_DATE(erfasst_am)                           AS erfasst_am,
       quelldatei
FROM raw_crm.kunde
QUALIFY ROW_NUMBER() OVER (PARTITION BY quelldatei, kunde_id
                           ORDER BY IFF(name = UPPER(name), 1, 0), name) = 1;

-- ---------------------------------------------------------------
-- 4  Governance-Angaben: classification vom Quellobjekt geerbt.
--    CREATE OR REPLACE löscht den Kommentar; deshalb steht er in derselben Datei.
COMMENT ON TABLE core.bestellung IS $$
owner:            Team A
classification:   vertraulich
source_lineage:   raw_shop.bestellung
contract_version: 1.0
freshness_slo:    verfügbar bis 03.00 des Folgetags
$$;
COMMENT ON TABLE core.bestellposition IS $$
owner:            Team A
classification:   vertraulich
source_lineage:   raw_shop.bestellposition, core.bestellung
contract_version: 1.0
freshness_slo:    verfügbar bis 03.00 des Folgetags
$$;
COMMENT ON TABLE core.kunde_abzug IS $$
owner:            Team A
classification:   vertraulich
source_lineage:   raw_crm.kunde
contract_version: 1.0
freshness_slo:    nach jedem Vollabzug, bis 07.00 des Folgetags
$$;

-- ---------------------------------------------------------------
-- 5  Assertions: Business Key eindeutig. Jede Zeile muss 0 zeigen.
SELECT 'core.bestellung' AS object_name,
       COUNT(*) - COUNT(DISTINCT bestell_id) AS duplicate_keys
FROM core.bestellung
UNION ALL
SELECT 'core.bestellposition', COUNT(*) - COUNT(DISTINCT bestell_id, position_nr)
FROM core.bestellposition
UNION ALL
SELECT 'core.kunde_abzug', COUNT(*) - COUNT(DISTINCT kunde_id, abzug_am)
FROM core.kunde_abzug;

-- ---------------------------------------------------------------
-- 6  Abweichung zum Raw Layer beziffern
SELECT (SELECT COUNT(*) FROM raw_crm.kunde)                        AS raw_rows,       -- 262'878
       (SELECT COUNT(*) FROM core.kunde_abzug)                     AS core_rows,      -- 262'764
       (SELECT COUNT(DISTINCT kunde_id) FROM core.kunde_abzug)     AS customers,      -- 94'043
       (SELECT COUNT(*) FROM core.kunde_abzug WHERE ort IS NULL)   AS without_city;   -- 2'727

SELECT COUNT(*)                                     AS line_count,      -- 84'310
       COUNT_IF(NOT hat_bestellung)                 AS without_order,   -- 141
       COUNT_IF(ist_gueltig)                        AS valid_lines,     -- 71'633
       SUM(IFF(ist_gueltig, umsatz, 0))             AS valid_revenue,   -- 4'299'423.38
       SUM(IFF(ist_gueltig AND NOT hatte_komma, umsatz, 0)) AS revenue_if_dropped  -- 4'298'437.86
FROM core.bestellposition;

-- Zeitzone: Bestellungen kurz nach Mitternacht fallen in UTC auf den Vortag
SELECT COUNT(*) AS orders_other_day_in_utc                     -- 4'760
FROM core.bestellung
WHERE TO_DATE(bestellzeit_utc) < bestelltag;

-- Bestellungen mit Kundennummer ohne Stammsatz: Fall für den Platzhalter -1
SELECT COUNT(*) AS orders_without_customer,                    -- 1'495
       COUNT(DISTINCT kunde_id) AS customer_ids                 -- 1'164
FROM core.bestellung b
WHERE NOT EXISTS (SELECT 1 FROM core.kunde_abzug k WHERE k.kunde_id = b.kunde_id);
