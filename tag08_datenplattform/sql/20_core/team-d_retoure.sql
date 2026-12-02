-- Team D, Sprint 2a: Retouren typisieren, Bestellbezug und Ladeschnitt kennzeichnen
-- Format: Lücke im Gerüst | Richtzeit: 30 Minuten | Sozialform: im Team
-- Tipps und Lösung: Lösungen/tag08_datenplattform/sql/20_core/team-d_retoure.md
--
-- Objekte           core.retoure, core.retourengrund
-- Grain             je Retoure (retoure_id); je Retourengrund
-- Kontrollwert      Zeilen wie in RAW; Kennzeichen beziffert (Abschnitt 4)
-- Ladeschnitt       1.1.2026, 00.00 Uhr Europe/Zurich, als Kennzeichen
--                   ist_nach_ladeschnitt; der Filter folgt in MART
-- Kontext           Rolle TEAM_D, Warehouse WH_TEAM_D
-- Ladelauf          Full Load aus RAW
-- Aufgabe           3.1 und 3.2 in sprint-2a_core-layer.md; drei Lücken

USE DATABASE cas_ada;

-- ---------------------------------------------------------------
-- 1  Retouren. Nichts wird entfernt: Auffällige Zeilen erhalten ein Kennzeichen.
--    Lücke 1: Kennzeichen für Retouren, deren Bestellnummer es im Shop nicht
--             gibt. Gegen welche Tabelle prüfen Sie, wenn Team A mit
--             core.bestellung noch nicht fertig ist? Die Tabelle gehört in
--             den LEFT JOIN, das Kennzeichen in die Spaltenliste.
--    Lücke 2: Kennzeichen für Retouren nach dem Ladeschnitt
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
       /* Lücke 1 */                          AS ist_ohne_bestellbezug,
       /* Lücke 2 */                          AS ist_nach_ladeschnitt
FROM raw_retoure.retoure r
LEFT JOIN (SELECT DISTINCT bestell_id FROM /* Lücke 1 */) b
       ON b.bestell_id = r.bestell_id;

-- ---------------------------------------------------------------
-- 2  Codeliste, bereits korrekt dekodiert (Latin-1 in Sprint 1)
CREATE OR REPLACE TABLE core.retourengrund AS
SELECT grund_id, bezeichnung, obergruppe
FROM raw_retoure.retourengrund;

-- ---------------------------------------------------------------
-- 3  Governance-Angaben
--    Lücke 3: classification von core.retoure, geerbt von den Quellen
COMMENT ON TABLE core.retoure IS $$
owner:            Team D
classification:   /* Lücke 3 */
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

-- Kennzeichen beziffern
SELECT COUNT(*)                        AS return_count,
       COUNT_IF(ist_ohne_bestellbezug) AS without_order,
       COUNT_IF(ist_nach_ladeschnitt)  AS after_cutoff,
       SUM(retourwert)                 AS return_value
FROM core.retoure;

-- Jede grund_id der Retouren muss in der Codeliste stehen
SELECT r.grund_id, COUNT(*) AS return_count, MAX(g.bezeichnung) AS reason
FROM core.retoure r
LEFT JOIN core.retourengrund g ON g.grund_id = r.grund_id
GROUP BY r.grund_id
ORDER BY r.grund_id;
