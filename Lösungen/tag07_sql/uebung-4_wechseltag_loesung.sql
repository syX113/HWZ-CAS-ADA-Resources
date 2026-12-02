-- Lösung: Mehr Zeilen als Positionen
-- Format: Fehlersuche | Richtzeit: 10 Minuten | Sozialform: einzeln, Abgleich zu zweit
-- Aufgabe: tag07_sql/uebung-4_wechseltag.sql | Tipps und Begründung: Lösungen/tag07_sql/uebung-4_wechseltag.md

-- ---------------------------------------------------------------
-- Kurzfassung
-- BETWEEN schliesst beide Grenzen ein. Am Wechseltag gilt gueltig_bis der
-- alten Version = gueltig_ab der neuen; eine Position an diesem Tag trifft
-- beide Versionen. Betroffen: 77 Positionen über dim_kunde (15.7. und
-- 15.11.2025), 135 über dim_artikel (Preiswechsel), zusammen 212 Zeilen und
-- 13'803.31 CHF zu viel.


-- ---------------------------------------------------------------
-- Die Lade-Query des Kollegen
-- erwartet: 71'845 Zeilen, 71'633 Positionen, 4'313'226.69
WITH colleague_load AS (
    SELECT b.bestelltag,
           COALESCE(k.kunde_sid, -1)   AS kunde_sid,
           COALESCE(a.artikel_sid, -1) AS artikel_sid,
           b.bestell_id,
           p.position_nr,
           p.umsatz
    FROM   ARBEIT.CORE.BESTELLPOSITION p
    JOIN   ARBEIT.CORE.BESTELLUNG b ON b.bestell_id = p.bestell_id
    LEFT JOIN ARBEIT.MART.DIM_KUNDE k
           ON k.kunde_id = b.kunde_id
          AND b.bestelltag BETWEEN k.gueltig_ab AND k.gueltig_bis
    LEFT JOIN ARBEIT.MART.DIM_ARTIKEL a
           ON a.artikel_id = p.artikel_id
          AND b.bestelltag BETWEEN a.gueltig_ab AND a.gueltig_bis
    WHERE  b.status IS DISTINCT FROM 'storniert'
)
SELECT COUNT(*)                                         AS row_count,
       COUNT(DISTINCT bestell_id || '-' || position_nr) AS line_count,
       SUM(umsatz)                                      AS revenue
FROM   colleague_load;


-- ---------------------------------------------------------------
-- Schritt 2 und 3 · Doppelte Positionen je Dimension
-- erwartet: über dim_kunde 77 Positionen, über dim_artikel 135, über beide 0;
--           zusätzliche Zeilen 212, zusätzlicher Umsatz 13'803.31
WITH colleague_load AS (
    SELECT b.bestelltag,
           COALESCE(k.kunde_sid, -1)   AS kunde_sid,
           COALESCE(a.artikel_sid, -1) AS artikel_sid,
           b.bestell_id,
           p.position_nr,
           p.umsatz
    FROM   ARBEIT.CORE.BESTELLPOSITION p
    JOIN   ARBEIT.CORE.BESTELLUNG b ON b.bestell_id = p.bestell_id
    LEFT JOIN ARBEIT.MART.DIM_KUNDE k
           ON k.kunde_id = b.kunde_id
          AND b.bestelltag BETWEEN k.gueltig_ab AND k.gueltig_bis
    LEFT JOIN ARBEIT.MART.DIM_ARTIKEL a
           ON a.artikel_id = p.artikel_id
          AND b.bestelltag BETWEEN a.gueltig_ab AND a.gueltig_bis
    WHERE  b.status IS DISTINCT FROM 'storniert'
),
per_line AS (
    SELECT bestell_id, position_nr, bestelltag,
           COUNT(*)                    AS row_count,
           COUNT(DISTINCT kunde_sid)   AS customer_versions,
           COUNT(DISTINCT artikel_sid) AS article_versions,
           MAX(umsatz)                 AS line_revenue
    FROM   colleague_load
    GROUP  BY bestell_id, position_nr, bestelltag
    HAVING COUNT(*) > 1
)
SELECT SUM(CASE WHEN customer_versions > 1 AND article_versions = 1 THEN 1 ELSE 0 END) AS lines_customer,
       SUM(CASE WHEN article_versions > 1 AND customer_versions = 1 THEN 1 ELSE 0 END) AS lines_article,
       SUM(CASE WHEN customer_versions > 1 AND article_versions > 1 THEN 1 ELSE 0 END) AS lines_both,
       SUM(row_count - 1)                                                              AS extra_rows,
       SUM((row_count - 1) * line_revenue)                                             AS extra_revenue
FROM   per_line;

-- An welchen Tagen trifft der Fehler über dim_kunde?
-- erwartet: 2025-07-15 und 2025-11-15, die Tage der Abzüge
WITH colleague_customer AS (
    SELECT b.bestell_id, b.bestelltag, COUNT(*) AS versions
    FROM   ARBEIT.CORE.BESTELLUNG b
    JOIN   ARBEIT.MART.DIM_KUNDE k
      ON   k.kunde_id = b.kunde_id
     AND   b.bestelltag BETWEEN k.gueltig_ab AND k.gueltig_bis
    WHERE  b.status IS DISTINCT FROM 'storniert'
    GROUP  BY b.bestell_id, b.bestelltag
    HAVING COUNT(*) > 1
)
SELECT bestelltag, COUNT(*) AS order_count
FROM   colleague_customer
GROUP  BY bestelltag
ORDER  BY bestelltag;

-- Korrektur: halboffen, der Wechseltag gehört der neuen Version
-- erwartet: 71'633 Zeilen, 71'633 Positionen, 4'299'423.38
WITH corrected_load AS (
    SELECT b.bestell_id,
           p.position_nr,
           p.umsatz
    FROM   ARBEIT.CORE.BESTELLPOSITION p
    JOIN   ARBEIT.CORE.BESTELLUNG b ON b.bestell_id = p.bestell_id
    LEFT JOIN ARBEIT.MART.DIM_KUNDE k
           ON k.kunde_id = b.kunde_id
          AND b.bestelltag >= k.gueltig_ab AND b.bestelltag < k.gueltig_bis
    LEFT JOIN ARBEIT.MART.DIM_ARTIKEL a
           ON a.artikel_id = p.artikel_id
          AND b.bestelltag >= a.gueltig_ab AND b.bestelltag < a.gueltig_bis
    WHERE  b.status IS DISTINCT FROM 'storniert'
)
SELECT COUNT(*)                                         AS row_count,
       COUNT(DISTINCT bestell_id || '-' || position_nr) AS line_count,
       SUM(umsatz)                                      AS revenue
FROM   corrected_load;
