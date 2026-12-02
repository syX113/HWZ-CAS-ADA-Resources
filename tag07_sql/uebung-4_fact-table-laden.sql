-- Die Fact Table laden
-- Format: Lücken ergänzen und Bilanz | Richtzeit: 20 Minuten | Sozialform: einzeln, Abgleich zu zweit
-- Tipps und Lösung: Lösungen/tag07_sql/uebung-4_fact-table-laden.md

-- ---------------------------------------------------------------
-- Ausgangslage
-- Das Star Schema braucht seine Fact Table. Entschieden ist: eine Zeile je
-- Position einer nicht stornierten Bestellung; Bestellungen ohne Status
-- zählen dazu. Jede Zeile zeigt auf die Version von Kunde und Artikel, die am
-- Bestelltag galt. Morgen arbeitet ein Team mit der Tabelle weiter und will
-- belegt haben, dass beim Laden nichts verloren ging.

-- ---------------------------------------------------------------
-- Daten
-- ARBEIT.CORE.BESTELLUNG, ARBEIT.CORE.BESTELLPOSITION, ARBEIT.MART.DIM_DATUM,
-- ARBEIT.MART.DIM_KUNDE, ARBEIT.MART.DIM_ARTIKEL
-- Voraussetzung: vorbereitung-2_dimensionen.sql ist gelaufen.

-- ---------------------------------------------------------------
-- Frage
-- Wie lautet die Lade-Query, und geht die Bilanz zwischen Quelle und Ziel
-- auf den Rappen auf?

-- ---------------------------------------------------------------
-- Ergebnis
-- Die ergänzte Lade-Query, Ihre Vorhersage und die gemessenen
-- Kontrollwerte, die Bilanz mit unerklärter Differenz.


-- ---------------------------------------------------------------
-- Schritt 1 · Vorhersage
-- Notieren Sie, bevor Sie die Lücken füllen:
--   Zeilen der Fact Table                         ...  (Grain aus Übung 3)
--   Zeilen mit kunde_sid = -1, mehr oder weniger als 1'000?   ...
--   Zeilen mit artikel_sid = -1                    ...


-- ---------------------------------------------------------------
-- Schritt 2 · Lücken ergänzen
-- Vier Lücken ???:
--   1 und 2: die Version, die am Bestelltag galt (halboffener Zeitraum)
--   3: Zeilen ohne gültige Version zeigen auf den Unknown Member -1
--   4: nur nicht stornierte Bestellungen, ohne die 25 ohne Status zu verlieren
-- Grain: eine Zeile je Position einer nicht stornierten Bestellung.
CREATE OR REPLACE TABLE ARBEIT.MART.FAKT_BESTELLUNG AS
SELECT d.datum_sid,
       ???                          AS kunde_sid,       -- Lücke 3
       COALESCE(a.artikel_sid, -1)  AS artikel_sid,
       b.bestell_id,                                     -- Degenerate Dimension
       p.position_nr,
       b.kanal,
       p.menge,                                          -- additiv
       p.umsatz                                          -- additiv
FROM   ARBEIT.CORE.BESTELLPOSITION p
JOIN   ARBEIT.CORE.BESTELLUNG b  ON b.bestell_id = p.bestell_id
JOIN   ARBEIT.MART.DIM_DATUM d   ON d.datum = b.bestelltag
LEFT JOIN ARBEIT.MART.DIM_KUNDE k
       ON k.kunde_id = b.kunde_id
      AND ???                                            -- Lücke 1
LEFT JOIN ARBEIT.MART.DIM_ARTIKEL a
       ON a.artikel_id = p.artikel_id
      AND ???                                            -- Lücke 2
WHERE  ???;                                              -- Lücke 4


-- ---------------------------------------------------------------
-- Schritt 3 · Kontrollwerte
SELECT COUNT(*)                                           AS row_count,
       SUM(umsatz)                                        AS revenue,
       COUNT(DISTINCT bestell_id)                         AS order_count,
       SUM(CASE WHEN kunde_sid = -1 THEN 1 ELSE 0 END)    AS unknown_customer_rows,
       SUM(CASE WHEN artikel_sid = -1 THEN 1 ELSE 0 END)  AS unknown_article_rows
FROM   ARBEIT.MART.FAKT_BESTELLUNG;

-- Woher kommen die Zeilen mit kunde_sid = -1? Die Query zeigt, wann die
-- zugehörigen Bestellungen aufgegeben wurden.
SELECT CASE WHEN b.bestelltag >= DATE '2025-11-15' THEN 'ab 15.11.2025'
            ELSE 'vor 15.11.2025' END AS period,
       COUNT(*)                       AS row_count
FROM   ARBEIT.MART.FAKT_BESTELLUNG f
JOIN   ARBEIT.CORE.BESTELLUNG b ON b.bestell_id = f.bestell_id
WHERE  f.kunde_sid = -1
GROUP  BY period
ORDER  BY period;


-- ---------------------------------------------------------------
-- Schritt 4 · Bilanz zwischen Quelle und Ziel
-- Quelle sind alle Positionen des Core Layers. Jeder bewusste Ausschluss
-- wird benannt und beziffert; übrig bleiben darf 0.00.
-- Ergänzen Sie die beiden Ausschlüsse ???.
-- Grain jeder CTE: eine Zeile mit einem Betrag.
WITH source AS (
    SELECT SUM(umsatz) AS amount
    FROM   ARBEIT.CORE.BESTELLPOSITION
),
excluded_cancelled AS (
    SELECT SUM(p.umsatz) AS amount
    FROM   ARBEIT.CORE.BESTELLPOSITION p
    JOIN   ARBEIT.CORE.BESTELLUNG b ON b.bestell_id = p.bestell_id
    WHERE  ???
),
excluded_without_order AS (
    SELECT SUM(p.umsatz) AS amount
    FROM   ARBEIT.CORE.BESTELLPOSITION p
    WHERE  ???
),
target AS (
    SELECT SUM(umsatz) AS amount
    FROM   ARBEIT.MART.FAKT_BESTELLUNG
)
SELECT s.amount                                    AS source_amount,
       c.amount                                    AS cancelled_amount,
       w.amount                                    AS without_order_amount,
       t.amount                                    AS target_amount,
       s.amount - c.amount - w.amount - t.amount   AS unexplained_difference
FROM   source s
CROSS JOIN excluded_cancelled c
CROSS JOIN excluded_without_order w
CROSS JOIN target t;
