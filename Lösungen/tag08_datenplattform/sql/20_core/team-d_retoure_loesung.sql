-- Lösung: Team D, Sprint 2a: Retouren typisieren, Bestellbezug und Ladeschnitt kennzeichnen
-- Format: Lücke im Gerüst | Richtzeit: 30 Minuten | Sozialform: im Team
-- Aufgabe: tag08_datenplattform/sql/20_core/team-d_retoure.sql | Tipps und Begründung: Lösungen/tag08_datenplattform/sql/20_core/team-d_retoure.md
--
-- Objekte           core.retoure, core.retourengrund
-- Grain             je Retoure (retoure_id); je Retourengrund
-- Kontrollwert      8'581 Retouren, davon 53 ohne gültigen Bestellbezug und
--                   224 nach dem Ladeschnitt; 6 Gründe
-- Ladeschnitt       1.1.2026, 00.00 Uhr Europe/Zurich, als Kennzeichen
--                   ist_nach_ladeschnitt; der Filter folgt in MART
-- Kontext           Rolle TEAM_D, Warehouse WH_TEAM_D
-- Ladelauf          Full Load aus RAW

USE DATABASE cas_ada;

-- ---------------------------------------------------------------
-- 1  Retouren. Nichts wird entfernt: Retouren ohne Bestellbezug und Retouren
--    nach dem Ladeschnitt bleiben in CORE und erhalten ein Kennzeichen.
--    Der Bestellbezug wird gegen RAW geprüft, damit Team D nicht auf den
--    Stand von core.bestellung warten muss. Ein korreliertes NOT EXISTS wie in
--    Review 1 erlaubt Snowflake nur in WHERE, nicht in der Spaltenliste;
--    deshalb ein LEFT JOIN. DISTINCT schützt vor einer doppelt geladenen
--    Bestellung im Raw Layer.
CREATE OR REPLACE TABLE core.retoure AS
SELECT r.retoure_id,
       r.bestell_id,
       r.kunde_id,
       r.artikel_id,
       CAST(r.menge AS INTEGER)               AS menge,
       r.grund_id,
       r.lager_id,
       TO_DATE(r.retourdatum)                 AS retourdatum,
       CAST(r.retourwert AS NUMBER(12, 2))    AS retourwert,
       b.bestell_id IS NULL                   AS ist_ohne_bestellbezug,
       TO_DATE(r.retourdatum) >= '2026-01-01'::DATE AS ist_nach_ladeschnitt
FROM raw_retoure.retoure r
LEFT JOIN (SELECT DISTINCT bestell_id FROM raw_shop.bestellung) b
       ON b.bestell_id = r.bestell_id;

-- ---------------------------------------------------------------
-- 2  Codeliste, bereits korrekt dekodiert (Latin-1 in Sprint 1)
CREATE OR REPLACE TABLE core.retourengrund AS
SELECT grund_id, bezeichnung, obergruppe
FROM raw_retoure.retourengrund;

-- ---------------------------------------------------------------
-- 3  Governance-Angaben
COMMENT ON TABLE core.retoure IS $$
owner:            Team D
classification:   vertraulich
source_lineage:   raw_retoure.retoure, raw_shop.bestellung
contract_version: 1.0
freshness_slo:    verfügbar bis 03.00 des Folgetags
$$;
COMMENT ON TABLE core.retourengrund IS $$
owner:            Team D
classification:   intern
source_lineage:   raw_retoure.retourengrund
contract_version: 1.0
freshness_slo:    bei Änderung, verfügbar am Folgetag
$$;

-- ---------------------------------------------------------------
-- 4  Assertion: retoure_id eindeutig (0)
SELECT COUNT(*) - COUNT(DISTINCT retoure_id) AS duplicate_keys FROM core.retoure;

-- Kennzeichen beziffern: 8'581 / 53 / 224
SELECT COUNT(*)                        AS return_count,
       COUNT_IF(ist_ohne_bestellbezug) AS without_order,
       COUNT_IF(ist_nach_ladeschnitt)  AS after_cutoff,
       SUM(retourwert)                 AS return_value          -- 523'656.97
FROM core.retoure;

-- Welche Gründe kommen vor? Jede grund_id der Retouren muss in der Codeliste stehen.
SELECT r.grund_id, COUNT(*) AS return_count, MAX(g.bezeichnung) AS reason
FROM core.retoure r
LEFT JOIN core.retourengrund g ON g.grund_id = r.grund_id
GROUP BY r.grund_id
ORDER BY r.grund_id;
