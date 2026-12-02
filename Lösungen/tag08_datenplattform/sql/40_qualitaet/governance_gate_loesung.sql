-- Lösung: Übergabe: Quality Gate für die fünf Governance-Angaben
-- Format: Code lesen | Richtzeit: 5 Minuten | Sozialform: im Team
-- Aufgabe: tag08_datenplattform/sql/40_qualitaet/governance_gate.sql | Tipps und Begründung: Lösungen/tag08_datenplattform/sql/40_qualitaet/governance_gate.md
--
-- Prüft           jede Tabelle und View in CORE und MART
-- Erwartet        keine Zeile. Jede Zeile nennt ein Objekt und die fehlenden Angaben.
-- Kontext         beliebige Teamrolle; die Prüfung liest nur

USE DATABASE cas_ada;

-- ---------------------------------------------------------------
-- 1  Gate: Objekte ohne vollständige Angaben. INFORMATION_SCHEMA führt
--    Schemanamen in Grossbuchstaben.
SELECT table_schema,
       table_name,
       table_type,
       ARRAY_TO_STRING(ARRAY_CONSTRUCT_COMPACT(
         IFF(comment ILIKE '%owner:%',            NULL, 'owner'),
         IFF(comment ILIKE '%classification:%',   NULL, 'classification'),
         IFF(comment ILIKE '%source_lineage:%',   NULL, 'source_lineage'),
         IFF(comment ILIKE '%contract_version:%', NULL, 'contract_version'),
         IFF(comment ILIKE '%freshness_slo:%',    NULL, 'freshness_slo')), ', ') AS missing_entries
FROM information_schema.tables
WHERE table_schema IN ('CORE', 'MART')
  AND (comment IS NULL
       OR comment NOT ILIKE '%owner:%'
       OR comment NOT ILIKE '%classification:%'
       OR comment NOT ILIKE '%source_lineage:%'
       OR comment NOT ILIKE '%contract_version:%'
       OR comment NOT ILIKE '%freshness_slo:%')
ORDER BY table_schema, table_name;

-- ---------------------------------------------------------------
-- 2  Übersicht für das Review: die Angaben je Objekt als Spalten.
--    Ein Muster in $$...$$ braucht keine doppelten Backslashes.
SELECT table_schema,
       table_name,
       REGEXP_SUBSTR(comment, $$owner:\s*([^\n]+)$$,            1, 1, 'e', 1) AS owner_entry,
       REGEXP_SUBSTR(comment, $$classification:\s*([^\n]+)$$,   1, 1, 'e', 1) AS classification_entry,
       REGEXP_SUBSTR(comment, $$contract_version:\s*([^\n]+)$$, 1, 1, 'e', 1) AS version_entry,
       REGEXP_SUBSTR(comment, $$freshness_slo:\s*([^\n]+)$$,    1, 1, 'e', 1) AS freshness_entry
FROM information_schema.tables
WHERE table_schema IN ('CORE', 'MART')
ORDER BY table_schema, table_name;

-- ---------------------------------------------------------------
-- 3  Regel für Fact Tables: classification ist die strengste aller Beiträge.
--    Erwartet: fakt_bestellung, fakt_ansicht und fakt_retoure vertraulich
--    (dim_kunde oder core.event), fakt_lagerbestand intern.
SELECT table_name,
       REGEXP_SUBSTR(comment, $$classification:\s*([^\n]+)$$, 1, 1, 'e', 1) AS classification_entry
FROM information_schema.tables
WHERE table_schema = 'MART' AND table_name LIKE 'FAKT%'
ORDER BY table_name;
