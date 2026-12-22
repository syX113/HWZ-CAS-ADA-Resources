-- Lösung: Team B, Sprint 3: fakt_ansicht aus dem Event Stream
-- Im Team
-- Aufgabe: tag08_datenplattform/sql/30_mart/team-b_fakt_ansicht.sql
-- Tipps und Erläuterungen: Lösungen/tag08_datenplattform/sql/30_mart/team-b_fakt_ansicht.md
--
-- Objekt            mart.fakt_ansicht
-- Grain             eine Zeile je Tag, Besucher, Artikel und Kanal
-- Kennzahl          ansichten: additiv
-- Ladeschnitt       1.1.2026, 00.00 Uhr Europe/Zurich (core.event.ist_vor_ladeschnitt);
--                   Tag in Europe/Zurich (core.event.datum)
-- Kontrollwert      Lauf vor 14.30: 183'753 Zeilen, 258'302 Ansichten.
--                   Lauf nach 14.30: 184'342 Zeilen, 259'269 Ansichten.
--                   Inferred Members: 2 Artikel, 636 Zeilen, 640 Ansichten
-- Kontext           Rolle TEAM_B, Warehouse WH_TEAM_B
-- Ladelauf          MERGE auf dem Grain: neue Kombinationen kommen hinzu,
--                   bestehende werden neu gezählt. Beliebig oft wiederholbar.

USE DATABASE cas_ada;

-- ---------------------------------------------------------------
-- 1  Non-breaking Change an dim_artikel (Data Contract 1.0 wird 1.1): neue Spalte.
--    Snowflake erlaubt DEFAULT nicht zusammen mit IF NOT EXISTS; die
--    bestehenden Sätze erhalten ihren Wert deshalb mit einem UPDATE.
ALTER TABLE mart.dim_artikel ADD COLUMN IF NOT EXISTS ist_inferred BOOLEAN;
UPDATE mart.dim_artikel SET ist_inferred = FALSE WHERE ist_inferred IS NULL;

-- ---------------------------------------------------------------
-- 2  Inferred Members vor dem Ladelauf: Je artikel_id aus dem Event Stream, die das
--    PIM nicht kennt, ein Satz mit eigenem Surrogate Key. Ein zweiter Lauf legt
--    nichts an, weil die Sätze dann existieren.
INSERT INTO mart.dim_artikel
  (artikel_id, bezeichnung, marke, kategorie, abteilung, listenpreis,
   gueltig_ab, gueltig_bis, ist_aktuell, ist_inferred)
SELECT e.artikel_id, 'unbekannt', 'unbekannt', 'unbekannt', 'unbekannt', NULL,
       '2025-01-01'::DATE, '9999-12-31'::DATE, TRUE, TRUE
FROM (SELECT DISTINCT artikel_id FROM core.event WHERE artikel_id IS NOT NULL) e
LEFT JOIN mart.dim_artikel d ON d.artikel_id = e.artikel_id
WHERE d.artikel_id IS NULL;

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
--    übernehmen. Wer nur fehlende Tage anfügt, verliert die Nachträge.
MERGE INTO mart.fakt_ansicht f
USING (
  SELECT d.datum_sid,
         e.besucher_id,
         COALESCE(a.artikel_sid, -1)                                 AS artikel_sid,
         COALESCE(c.kanal_sid, -1)                                   AS kanal_sid,
         COALESCE(k.kunde_sid, IFF(e.kunde_id IS NULL, -2, -1))      AS kunde_sid,
         COUNT(*)                                                    AS ansichten
  FROM core.event e
  JOIN mart.dim_datum d         ON d.datum = e.datum
  LEFT JOIN mart.dim_artikel a  ON a.artikel_id = e.artikel_id
                               AND e.datum >= a.gueltig_ab AND e.datum < a.gueltig_bis
  LEFT JOIN mart.dim_kanal c    ON c.kanal_id = e.kanal
  LEFT JOIN mart.dim_kunde k    ON k.kunde_id = e.kunde_id
                               AND e.datum >= k.gueltig_ab AND e.datum < k.gueltig_bis
  WHERE e.typ = 'ansicht'
    AND e.ist_vor_ladeschnitt
  GROUP BY 1, 2, 3, 4, 5
) q
ON  f.datum_sid = q.datum_sid AND f.besucher_id = q.besucher_id
AND f.artikel_sid = q.artikel_sid AND f.kanal_sid = q.kanal_sid
WHEN MATCHED AND (f.ansichten <> q.ansichten OR f.kunde_sid <> q.kunde_sid) THEN UPDATE SET
  ansichten = q.ansichten, kunde_sid = q.kunde_sid
WHEN NOT MATCHED THEN INSERT (datum_sid, besucher_id, artikel_sid, kanal_sid, kunde_sid, ansichten)
  VALUES (q.datum_sid, q.besucher_id, q.artikel_sid, q.kanal_sid, q.kunde_sid, q.ansichten);

COMMENT ON TABLE mart.fakt_ansicht IS $$
owner:            Team B
classification:   vertraulich
source_lineage:   core.event, mart.dim_datum, mart.dim_artikel, mart.dim_kanal, mart.dim_kunde
contract_version: 1.0 (gegen dim_artikel 1.1, dim_kunde 1.0, dim_kanal 1.0, dim_datum 1.0)
freshness_slo:    stündlich, spätestens 60 Minuten nach Ankunft eines Events
$$;

-- ---------------------------------------------------------------
-- 5  Kontrolle. Vor 14.30: 183'753 / 258'302. Nach 14.30: 184'342 / 259'269.
SELECT COUNT(*) AS row_count, SUM(ansichten) AS view_count FROM mart.fakt_ansicht;

-- Grain eindeutig (0)
SELECT COUNT(*) - COUNT(DISTINCT datum_sid, besucher_id, artikel_sid, kanal_sid) AS duplicate_grain
FROM mart.fakt_ansicht;

-- Vollständigkeit gegen CORE: Summe ansichten = Ansichten vor dem Ladeschnitt
SELECT COUNT(*) AS core_views
FROM core.event
WHERE typ = 'ansicht' AND ist_vor_ladeschnitt;

-- Inferred Members und ihre Facts: 2 Sätze; 636 Zeilen mit 640 Ansichten
SELECT COUNT(DISTINCT a.artikel_id) AS inferred_articles,
       COUNT(*)                     AS fact_rows,
       SUM(f.ansichten)             AS view_count
FROM mart.fakt_ansicht f
JOIN mart.dim_artikel a ON a.artikel_sid = f.artikel_sid
WHERE a.ist_inferred;

-- Platzhalter: 99'571 Zeilen nicht angemeldet (-2), 2'152 ohne Stammsatz (-1)
SELECT kunde_sid, COUNT(*) AS row_count
FROM mart.fakt_ansicht
WHERE kunde_sid < 0
GROUP BY kunde_sid
ORDER BY kunde_sid;

-- Zum Vergleich, nicht ausführen: das Muster «fehlende Tage anfügen».
-- Nach 14.30 fallen alle nachgetragenen Ansichten auf Tage, die schon Zeilen
-- haben; die Query fügt nichts an und bleibt bei 183'753 / 258'302 stehen.
-- INSERT INTO mart.fakt_ansicht
-- SELECT ... FROM (...) q
-- WHERE q.datum_sid NOT IN (SELECT DISTINCT datum_sid FROM mart.fakt_ansicht);
