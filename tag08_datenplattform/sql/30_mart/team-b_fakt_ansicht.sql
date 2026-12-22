-- Team B, Sprint 3: fakt_ansicht aus dem Event Stream
-- Im Team
-- Tipps und Lösung: Lösungen/tag08_datenplattform/sql/30_mart/team-b_fakt_ansicht.md
--
-- Objekt            mart.fakt_ansicht
-- Grain             eine Zeile je Tag, Besucher, Artikel und Kanal
-- Kennzahl          ansichten: additiv
-- Ladeschnitt       1.1.2026, 00.00 Uhr Europe/Zurich (core.event.ist_vor_ladeschnitt);
--                   Tag in Europe/Zurich (core.event.datum)
-- Kontrollwert      Summe ansichten = Ansichten in CORE vor dem Ladeschnitt
--                   (Abschnitt 5); zwei Läufe: vor und nach 14.30 Uhr
-- Kontext           Rolle TEAM_B, Warehouse WH_TEAM_B
-- Ladelauf          MERGE auf dem Grain: neue Kombinationen kommen hinzu,
--                   bestehende werden neu gezählt. Beliebig oft wiederholbar.
-- Aufgabe           5.1 und 5.2 in sprint-3_fact-tables.md; fünf Lücken

USE DATABASE cas_ada;

-- ---------------------------------------------------------------
-- 1  Non-breaking Change an dim_artikel (Data Contract 1.0 wird 1.1): neue Spalte.
--    Warum ist das 1.1 und nicht 2.0? (Vorlage Data Contract, Versionierung)
--    Snowflake erlaubt DEFAULT nicht zusammen mit IF NOT EXISTS; die
--    bestehenden Sätze erhalten ihren Wert deshalb mit einem UPDATE.
ALTER TABLE mart.dim_artikel ADD COLUMN IF NOT EXISTS ist_inferred BOOLEAN;
UPDATE mart.dim_artikel SET ist_inferred = FALSE WHERE ist_inferred IS NULL;

-- ---------------------------------------------------------------
-- 2  Inferred Members vor dem Ladelauf: Je artikel_id aus dem Event Stream, die das
--    PIM nicht kennt, ein Satz mit eigenem Surrogate Key.
--    Lücke 1: Woran erkennt die Query eine artikel_id ohne Satz in
--    dim_artikel? Warum legt ein zweiter Lauf nichts mehr an?
INSERT INTO mart.dim_artikel
  (artikel_id, bezeichnung, marke, kategorie, abteilung, listenpreis,
   gueltig_ab, gueltig_bis, ist_aktuell, ist_inferred)
SELECT e.artikel_id, 'unbekannt', 'unbekannt', 'unbekannt', 'unbekannt', NULL,
       '2025-01-01'::DATE, '9999-12-31'::DATE, TRUE, TRUE
FROM (SELECT DISTINCT artikel_id FROM core.event WHERE artikel_id IS NOT NULL) e
LEFT JOIN mart.dim_artikel d ON d.artikel_id = e.artikel_id
WHERE /* Lücke 1 */;

COMMENT ON TABLE mart.dim_artikel IS $$
owner:            Team B
classification:   intern
source_lineage:   core.artikel, core.preishistorie
contract_version: 1.1
freshness_slo:    verfügbar bis 07.00 des Folgetags
$$;

-- ---------------------------------------------------------------
-- 3  Fact Table einmal anlegen; sie bleibt über die Läufe bestehen
CREATE TABLE IF NOT EXISTS mart.fakt_ansicht (
  datum_sid    NUMBER,
  besucher_id  VARCHAR,
  artikel_sid  NUMBER,
  kanal_sid    NUMBER,
  kunde_sid    NUMBER,     -- -2: nicht angemeldet, -1: Kundennummer ohne Stammsatz
  ansichten    NUMBER
);

-- ---------------------------------------------------------------
-- 4  Ladelauf: Ansichten bis zum Ladeschnitt je Grain zählen und per MERGE
--    übernehmen.
--    Lücke 2: kunde_sid. Wann -2, wann -1? (Beschluss aus Aufgabe 1.4)
--    Lücke 3: Welche Events zählen als Ansicht, und welche liegen vor
--             dem Ladeschnitt?
--    Lücke 4: Key des MERGE: der Grain. Gehört kunde_sid dazu?
MERGE INTO mart.fakt_ansicht f
USING (
  SELECT d.datum_sid,
         e.besucher_id,
         COALESCE(a.artikel_sid, -1)  AS artikel_sid,
         COALESCE(c.kanal_sid, -1)    AS kanal_sid,
         /* Lücke 2 */                AS kunde_sid,
         COUNT(*)                     AS ansichten
  FROM core.event e
  JOIN mart.dim_datum d         ON d.datum = e.datum
  LEFT JOIN mart.dim_artikel a  ON a.artikel_id = e.artikel_id
                               AND e.datum >= a.gueltig_ab AND e.datum < a.gueltig_bis
  LEFT JOIN mart.dim_kanal c    ON c.kanal_id = e.kanal
  LEFT JOIN mart.dim_kunde k    ON k.kunde_id = e.kunde_id
                               AND e.datum >= k.gueltig_ab AND e.datum < k.gueltig_bis
  WHERE /* Lücke 3 */
  GROUP BY 1, 2, 3, 4, 5
) q
ON /* Lücke 4 */
WHEN MATCHED AND (f.ansichten <> q.ansichten OR f.kunde_sid <> q.kunde_sid) THEN UPDATE SET
  ansichten = q.ansichten, kunde_sid = q.kunde_sid
WHEN NOT MATCHED THEN INSERT (datum_sid, besucher_id, artikel_sid, kanal_sid, kunde_sid, ansichten)
  VALUES (q.datum_sid, q.besucher_id, q.artikel_sid, q.kanal_sid, q.kunde_sid, q.ansichten);

-- Lücke 5: classification. Welcher Beitrag ist am strengsten eingestuft?
COMMENT ON TABLE mart.fakt_ansicht IS $$
owner:            Team B
classification:   /* Lücke 5 */
source_lineage:   core.event, mart.dim_datum, mart.dim_artikel, mart.dim_kanal, mart.dim_kunde
contract_version: 1.0 (gegen dim_artikel 1.1, dim_kunde 1.0, dim_kanal 1.0, dim_datum 1.0)
freshness_slo:    stündlich, spätestens 60 Minuten nach Ankunft eines Events
$$;

-- ---------------------------------------------------------------
-- 5  Kontrolle: Zeilen und Ansichten notieren, vor und nach 14.30 Uhr
SELECT COUNT(*) AS row_count, SUM(ansichten) AS view_count FROM mart.fakt_ansicht;

-- Grain eindeutig (0)
SELECT COUNT(*) - COUNT(DISTINCT datum_sid, besucher_id, artikel_sid, kanal_sid) AS duplicate_grain
FROM mart.fakt_ansicht;

-- Vollständigkeit gegen CORE: gleich der Summe ansichten?
SELECT COUNT(*) AS core_views
FROM core.event
WHERE typ = 'ansicht' AND ist_vor_ladeschnitt;

-- Inferred Members und ihre Facts: Wie viele Artikel, Zeilen und Ansichten?
SELECT COUNT(DISTINCT a.artikel_id) AS inferred_articles,
       COUNT(*)                     AS fact_rows,
       SUM(f.ansichten)             AS view_count
FROM mart.fakt_ansicht f
JOIN mart.dim_artikel a ON a.artikel_sid = f.artikel_sid
WHERE a.ist_inferred;

-- Platzhalter: Zeilen nicht angemeldet (-2) und ohne Stammsatz (-1)
SELECT kunde_sid, COUNT(*) AS row_count
FROM mart.fakt_ansicht
WHERE kunde_sid < 0
GROUP BY kunde_sid
ORDER BY kunde_sid;

-- Zum Vergleich, nicht ausführen: das Muster «fehlende Tage anfügen»
-- (Aufgabe 5.2, Lauf A). Was fügt es nach 14.30 Uhr an?
-- INSERT INTO mart.fakt_ansicht
-- SELECT ... FROM (...) q
-- WHERE q.datum_sid NOT IN (SELECT DISTINCT datum_sid FROM mart.fakt_ansicht);
