-- Mehr Zeilen als Positionen
-- Format: Fehlersuche | Richtzeit: 10 Minuten | Sozialform: einzeln, Abgleich zu zweit
-- Tipps und Lösung: Lösungen/tag07_sql/uebung-4_wechseltag.md

-- ---------------------------------------------------------------
-- Ausgangslage
-- Ein Kollege hat die Fact Table mit einer eigenen Lade-Query gebaut. Die
-- nächtliche Kontrolle meldet 71'845 Zeilen und 4'313'226.69 CHF Umsatz. Die
-- Quelle hat sich nicht verändert: 71'633 Positionen nicht stornierter
-- Bestellungen mit 4'299'423.38 CHF. Seine Query unterscheidet sich von
-- der Musterlösung in zwei Bedingungen.

-- ---------------------------------------------------------------
-- Daten
-- ARBEIT.CORE.BESTELLUNG, ARBEIT.CORE.BESTELLPOSITION, ARBEIT.MART.DIM_KUNDE,
-- ARBEIT.MART.DIM_ARTIKEL
-- Voraussetzung: vorbereitung-2_dimensionen.sql ist gelaufen.

-- ---------------------------------------------------------------
-- Frage
-- Welche Positionen erscheinen doppelt, und warum gerade diese?

-- ---------------------------------------------------------------
-- Ergebnis
-- Die beiden fehlerhaften Bedingungen, Ihre Vorhersage, welche Positionen
-- betroffen sind, die Zahl der betroffenen Positionen je Dimension, die
-- Korrektur.


-- ---------------------------------------------------------------
-- Die Lade-Query des Kollegen
-- Ohne CREATE TABLE und gekürzt auf die Spalten, die für die Fehlersuche
-- nötig sind.
-- Grain gemeint: eine Zeile je Position einer nicht stornierten Bestellung.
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
-- Schritt 1 · Vorhersage
-- Die Gültigkeitszeiträume enden an dem Tag, an dem die nächste Version
-- beginnt (gueltig_bis = gueltig_ab der Nachfolgerin). Welche Positionen
-- treffen mit BETWEEN zwei Versionen? An welchen Tagen liegen sie für
-- dim_kunde, an welchen für dim_artikel?
-- Ihre Vorhersage: ...


-- ---------------------------------------------------------------
-- Schritt 2 · Die doppelten Positionen finden
-- Ergänzen Sie die Bedingung ???: Gesucht sind Positionen, die mehr als
-- eine Zeile erzeugen. Zählen Sie getrennt, ob der Kunde oder der Artikel
-- doppelt getroffen wird.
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
SELECT bestell_id,
       position_nr,
       bestelltag,
       COUNT(*)                    AS row_count,
       COUNT(DISTINCT kunde_sid)   AS customer_versions,
       COUNT(DISTINCT artikel_sid) AS article_versions
FROM   colleague_load
GROUP  BY bestell_id, position_nr, bestelltag
HAVING ???
ORDER  BY bestelltag
LIMIT  20;


-- ---------------------------------------------------------------
-- Schritt 3 · Zählen und korrigieren
-- Wie viele Positionen trifft der Fehler über dim_kunde, wie viele über
-- dim_artikel? Wie gross ist der doppelt gezählte Umsatz? Schreiben Sie die
-- beiden Zeilen so, dass der Wechseltag nur der neuen Version gehört, und
-- prüfen Sie: 71'633 Zeilen, 4'299'423.38 CHF.
