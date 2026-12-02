-- Team A, Sprint 2a: Bestellungen, Positionen und Kundenabzüge typisieren
-- Format: Lücke im Gerüst | Richtzeit: 30 Minuten | Sozialform: im Team
-- Tipps und Lösung: Lösungen/tag08_datenplattform/sql/20_core/team-a_bestellung_kunde.md
--
-- Objekte           core.bestellung, core.bestellposition, core.kunde_abzug
-- Grain             je Bestellung; je Bestellposition; je Kunde und Abzug
-- Kontrollwert      Zeilen wie in RAW, ausser Dubletten im CRM (Abschnitt 6)
-- Ladeschnitt       1.1.2026, 00.00 Uhr Europe/Zurich (wirkt erst in MART)
-- Kontext           Rolle TEAM_A, Warehouse WH_TEAM_A
-- Ladelauf          Full Load aus RAW: jeder Lauf ersetzt die Tabellen ganz
-- Aufgabe           3.1 und 3.2 in sprint-2a_core-layer.md; fünf Lücken

USE DATABASE cas_ada;

-- ---------------------------------------------------------------
-- 1  Bestellung. bestelldatum ist Lokalzeit Europe/Zurich.
--    Lücke 1: bestelltag ist der Tag für Kalender und Gültigkeitszeiträume.
--    Aus welchem Timestamp wird er abgeleitet, und warum nicht aus
--    bestellzeit_utc? (Aufgabe 1.3)
CREATE OR REPLACE TABLE core.bestellung AS
SELECT bestell_id,
       kunde_id,
       TO_TIMESTAMP_NTZ(bestelldatum)                                          AS bestelldatum,
       CONVERT_TIMEZONE('Europe/Zurich', 'UTC', TO_TIMESTAMP_NTZ(bestelldatum)) AS bestellzeit_utc,
       /* Lücke 1 */                                                           AS bestelltag,
       status,
       COALESCE(status = 'storniert', FALSE)                                   AS ist_storniert,
       kanal,
       CAST(anzahl_artikel AS INTEGER)                                         AS anzahl_artikel,
       quelldatei
FROM raw_shop.bestellung;

-- ---------------------------------------------------------------
-- 2  Positionen
--    Lücke 2: Zwölf Preise stehen mit Dezimalkomma. Korrigieren oder
--    verwerfen? Wer korrigiert, schreibt hier den Ausdruck für den Preis.
--    Lücke 3: Wann ist eine Position gültig? Es gibt Positionen ohne
--    Bestellung und stornierte Bestellungen.
CREATE OR REPLACE TABLE core.bestellposition AS
SELECT p.bestell_id,
       CAST(p.position_nr AS INTEGER)                    AS position_nr,
       p.artikel_id,
       CAST(p.menge AS INTEGER)                          AS menge,
       CAST(/* Lücke 2 */ AS NUMBER(12, 2))              AS einzelpreis,
       p.einzelpreis LIKE '%,%'                          AS hatte_komma,
       CAST(p.menge AS INTEGER) * CAST(/* Lücke 2 */ AS NUMBER(12, 2)) AS umsatz,
       p.status,
       b.bestell_id IS NOT NULL                          AS hat_bestellung,
       /* Lücke 3 */                                     AS ist_gueltig,
       p.quelldatei
FROM raw_shop.bestellposition p
LEFT JOIN core.bestellung b ON b.bestell_id = p.bestell_id;

-- ---------------------------------------------------------------
-- 3  Kundenabzüge: je Abzug eine Zeile je Kunde.
--    Lücke 4: Die Dubletten unterscheiden sich nur im Namen, der in
--    Grossbuchstaben steht. Welche Sortierung behält die normale Schreibweise?
--    Der Text 'nan' ist kein Ort; zwei Länder kommen in zwei Schreibweisen vor.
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
QUALIFY ROW_NUMBER() OVER (PARTITION BY quelldatei, kunde_id ORDER BY /* Lücke 4 */) = 1;

-- ---------------------------------------------------------------
-- 4  Governance-Angaben. CREATE OR REPLACE löscht den Kommentar; deshalb
--    steht er in derselben Datei.
--    Lücke 5: classification von core.bestellposition. Die Quelle
--    raw_shop.bestellposition ist intern; was erbt die Tabelle noch?
COMMENT ON TABLE core.bestellung IS $$
owner:            Team A
classification:   vertraulich
source_lineage:   raw_shop.bestellung
contract_version: 1.0
freshness_slo:    verfügbar bis 03.00 des Folgetags
$$;
COMMENT ON TABLE core.bestellposition IS $$
owner:            Team A
classification:   /* Lücke 5 */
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
SELECT (SELECT COUNT(*) FROM raw_crm.kunde)                        AS raw_rows,
       (SELECT COUNT(*) FROM core.kunde_abzug)                     AS core_rows,
       (SELECT COUNT(DISTINCT kunde_id) FROM core.kunde_abzug)     AS customers,
       (SELECT COUNT(*) FROM core.kunde_abzug WHERE ort IS NULL)   AS without_city;

-- Aufgabe 3.2: Was kostet das Verwerfen der zwölf Komma-Preise?
SELECT COUNT(*)                                     AS line_count,
       COUNT_IF(NOT hat_bestellung)                 AS without_order,
       COUNT_IF(ist_gueltig)                        AS valid_lines,
       SUM(IFF(ist_gueltig, umsatz, 0))             AS valid_revenue,
       SUM(IFF(ist_gueltig AND NOT hatte_komma, umsatz, 0)) AS revenue_if_dropped
FROM core.bestellposition;

-- Vorhersage zu Aufgabe 1.3: Wie viele Bestellungen fallen in UTC auf den Vortag?
SELECT COUNT(*) AS orders_other_day_in_utc
FROM core.bestellung
WHERE TO_DATE(bestellzeit_utc) < bestelltag;

-- Bestellungen mit Kundennummer ohne Stammsatz: ein Fall für welchen Platzhalter?
SELECT COUNT(*) AS orders_without_customer, COUNT(DISTINCT kunde_id) AS customer_ids
FROM core.bestellung b
WHERE NOT EXISTS (SELECT 1 FROM core.kunde_abzug k WHERE k.kunde_id = b.kunde_id);
