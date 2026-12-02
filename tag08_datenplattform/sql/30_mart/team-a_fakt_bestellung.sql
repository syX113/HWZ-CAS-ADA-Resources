-- Team A, Sprint 3: fakt_bestellung
-- Format: Lücke im Gerüst | Richtzeit: 40 Minuten | Sozialform: im Team
-- Tipps und Lösung: Lösungen/tag08_datenplattform/sql/30_mart/team-a_fakt_bestellung.md
--
-- Objekt            mart.fakt_bestellung
-- Grain             eine Zeile je Position einer nicht stornierten Bestellung
--                   (wie an Tag 7); bestell_id und position_nr als Degenerate
--                   Dimension. Dimensionen: Tag, Kunde, Artikel, Kanal.
-- Kennzahlen        menge, umsatz: additiv über alle Dimensionen
-- Ladeschnitt       1.1.2026, 00.00 Uhr Europe/Zurich, auf bestelltag
-- Kontrollwert      Zeilen und Umsatz wie die gültigen Positionen in CORE
--                   (Abschnitt 2)
-- Kontext           Rolle TEAM_A, Warehouse WH_TEAM_A
-- Ladelauf          Full Load: Die Batch-Quellen liefern vollständig, jeder Lauf
--                   berechnet die Tabelle neu. Wiederholen ändert nichts.
-- Aufgabe           5.1 in sprint-3_fact-tables.md; fünf Lücken

USE DATABASE cas_ada;

-- Lücke 1: Kundenversion, die am Bestelltag galt (halboffener Zeitraum)
-- Lücke 2: Artikelversion, die am Bestelltag galt
-- Lücke 3: Welche Positionen gehören in die Tabelle, und wo liegt der
--          Ladeschnitt?
CREATE OR REPLACE TABLE mart.fakt_bestellung AS
SELECT d.datum_sid,
       COALESCE(k.kunde_sid, -1)    AS kunde_sid,      -- Kundennummer ohne Stammsatz
       COALESCE(a.artikel_sid, -1)  AS artikel_sid,
       COALESCE(c.kanal_sid, -1)    AS kanal_sid,
       p.bestell_id,                                    -- Degenerate Dimension
       p.position_nr,
       p.menge,
       p.umsatz
FROM core.bestellposition p
JOIN core.bestellung b        ON b.bestell_id = p.bestell_id
JOIN mart.dim_datum d         ON d.datum = b.bestelltag
LEFT JOIN mart.dim_kunde k    ON k.kunde_id = b.kunde_id
                             AND /* Lücke 1 */
LEFT JOIN mart.dim_artikel a  ON a.artikel_id = p.artikel_id
                             AND /* Lücke 2 */
LEFT JOIN mart.dim_kanal c    ON c.kanal_id = b.kanal
WHERE /* Lücke 3 */;

-- Governance: Die Fact Table erbt von allen Beiträgen. Freshness: die
-- trägste Quelle.
-- Lücke 4: classification. Welcher Beitrag ist am strengsten eingestuft?
COMMENT ON TABLE mart.fakt_bestellung IS $$
owner:            Team A
classification:   /* Lücke 4 */
source_lineage:   core.bestellposition, core.bestellung, mart.dim_datum, mart.dim_kunde,
                  mart.dim_artikel, mart.dim_kanal
contract_version: 1.0 (gegen dim_kunde 1.0, dim_artikel 1.1, dim_kanal 1.0, dim_datum 1.0)
freshness_slo:    verfügbar bis 07.00 des Folgetags
$$;

-- ---------------------------------------------------------------
-- 1  Grain belegen: Snowflake erzwingt keinen Primary Key. Erwartet: 0
--    Lücke 5: Welche Spalten bilden den Grain?
SELECT COUNT(*) - COUNT(DISTINCT /* Lücke 5 */) AS duplicate_grain
FROM mart.fakt_bestellung;

-- ---------------------------------------------------------------
-- 2  Vollständigkeit gegen CORE: Stimmen Zeilen und Umsatz auf beiden Seiten
--    überein?
SELECT (SELECT COUNT(*)    FROM core.bestellposition WHERE ist_gueltig) AS core_rows,
       (SELECT SUM(umsatz) FROM core.bestellposition WHERE ist_gueltig) AS core_revenue,
       (SELECT COUNT(*)    FROM mart.fakt_bestellung)                  AS fact_rows,
       (SELECT SUM(umsatz) FROM mart.fakt_bestellung)                  AS fact_revenue;

-- ---------------------------------------------------------------
-- 3  Platzhalter statt Entfernung. Wie viele Zeilen und wie viel Umsatz
--    tragen kunde_sid -1? Ist das ein Fehler? (Aufgabe 5.4, Meldung e)
SELECT COUNT_IF(kunde_sid = -1)               AS unknown_customer_rows,
       SUM(IFF(kunde_sid = -1, umsatz, 0))    AS unknown_customer_revenue,
       COUNT_IF(artikel_sid = -1)             AS unknown_article_rows,
       COUNT_IF(kanal_sid = -1)               AS unknown_channel_rows
FROM mart.fakt_bestellung;

-- ---------------------------------------------------------------
-- 4  Falle Fan-out: derselbe Anschluss an dim_artikel ohne Zeitraumbedingung.
--    Wie viele Zeilen und welcher Umsatz? Woher kommt der Zuwachs? Was hätte
--    die Grain-Prüfung aus Abschnitt 1 gemeldet, wenn diese Zeilen in der
--    Fact Table stünden?
SELECT COUNT(*)                                       AS row_count,
       COUNT(*) - COUNT(DISTINCT p.bestell_id, p.position_nr) AS duplicate_grain,
       SUM(p.umsatz)                                  AS revenue
FROM core.bestellposition p
JOIN core.bestellung b       ON b.bestell_id = p.bestell_id
JOIN mart.dim_artikel a      ON a.artikel_id = p.artikel_id
WHERE p.ist_gueltig;

-- ---------------------------------------------------------------
-- 5  Wie viele Zeilen ergäbe der gröbere Grain Tag, Kunde, Artikel, Kanal?
--    Ändert sich der Umsatz? Was folgt daraus für einen Kontrollwert, der
--    ohne Angabe des Grains genannt wird?
SELECT COUNT(*) AS rows_on_coarser_grain
FROM (SELECT DISTINCT datum_sid, kunde_sid, artikel_sid, kanal_sid FROM mart.fakt_bestellung);
