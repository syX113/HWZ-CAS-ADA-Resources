-- Ein abgeschlossenes Quartal
-- Format: Erklärung in drei Sätzen, Abwägung mit Kipppunkt | Richtzeit: 15 Minuten, danach 10 Minuten Plenum | Sozialform: zu zweit
-- Tipps und Lösung: Lösungen/tag07_sql/uebung-5_abgeschlossenes-quartal.md

-- ---------------------------------------------------------------
-- Ausgangslage
-- Das Controlling hat im April den Umsatz des ersten Quartals je
-- Kundensegment abgeschlossen; die Prämien im Vertrieb hängen daran. Der
-- Bericht ist eine View, die jede Bestellung mit dem Segment aus dem
-- neuesten CRM-Abzug verbindet. Im August zeigt dieselbe View für «neu» 0.00
-- statt 137'086.06. Zugleich wünscht der Vertrieb ein Dashboard «Umsatz je
-- Segment und Monat», das 40 Personen jeden Morgen öffnen; der Stand des
-- Vortags genügt.
--
-- So ist der Bericht gebaut, nur lesen:
--   SELECT COALESCE(k.segment, 'UNBEKANNT') AS segment, SUM(p.umsatz) AS revenue
--   FROM   ARBEIT.CORE.BESTELLPOSITION p
--   JOIN   ARBEIT.CORE.BESTELLUNG b ON b.bestell_id = p.bestell_id
--   LEFT JOIN ARBEIT.CORE.KUNDE k ON k.kunde_id = b.kunde_id   -- neuester Abzug
--   WHERE  b.status IS DISTINCT FROM 'storniert'
--     AND  b.bestelltag < DATE '2025-04-01'
--   GROUP BY 1

-- ---------------------------------------------------------------
-- Daten
-- ARBEIT.CORE.BESTELLUNG, ARBEIT.CORE.BESTELLPOSITION,
-- ARBEIT.CORE.KUNDE_ABZUG, ARBEIT.MART.DIM_KUNDE

-- ---------------------------------------------------------------
-- Frage
-- Welche Zahl gilt für die Prämien, und wie bauen Sie die beiden Berichte?

-- ---------------------------------------------------------------
-- Ergebnis
-- Drei Sätze an das Controlling. Je Bericht die Lesart des Segments, die
-- Bauform mit Begründung und eine Bedingung, unter der Ihre Entscheidung
-- kippt. Mehr als eine Lösung ist vertretbar.


-- ---------------------------------------------------------------
-- Schritt 1 · Vorhersage (2 Minuten)
-- a) Ändert sich die Summe des Quartals zwischen April und August?
-- b) Wohin wandern die 137'086.06 von «neu»?
-- c) Bleibt die Lesart «Segment am Bestelltag» aus DIM_KUNDE seit April
--    unverändert?
-- ...


-- ---------------------------------------------------------------
-- Schritt 2 · Prüfung (3 Minuten)
-- Dasselbe Quartal, viermal gelesen: mit dem Abzug, der beim Abruf im April,
-- im August und im Dezember der neueste war, und mit der Version, die am
-- Bestelltag galt (DIM_KUNDE, Type 2, halboffener Zeitraum).
-- Grain von q1_lines: eine Zeile je Position einer nicht stornierten
-- Bestellung im ersten Quartal.
WITH q1_lines AS (
    SELECT b.kunde_id, b.bestelltag, p.umsatz
    FROM   ARBEIT.CORE.BESTELLPOSITION p
    JOIN   ARBEIT.CORE.BESTELLUNG b ON b.bestell_id = p.bestell_id
    WHERE  b.status IS DISTINCT FROM 'storniert'
      AND  b.bestelltag < DATE '2025-04-01'
),
-- Grain von readings: eine Zeile je Position und Lesart.
readings AS (
    SELECT CASE a.abzug_am WHEN DATE '2025-03-15' THEN 'april'
                           WHEN DATE '2025-07-15' THEN 'august'
                           ELSE 'december' END   AS reading,
           COALESCE(k.segment, 'UNBEKANNT')      AS segment,
           l.umsatz
    FROM   q1_lines l
    CROSS JOIN (SELECT DISTINCT abzug_am FROM ARBEIT.CORE.KUNDE_ABZUG) a
    LEFT JOIN ARBEIT.CORE.KUNDE_ABZUG k
           ON k.kunde_id = l.kunde_id AND k.abzug_am = a.abzug_am
    UNION ALL
    SELECT 'order_day', COALESCE(d.segment, 'UNBEKANNT'), l.umsatz
    FROM   q1_lines l
    LEFT JOIN ARBEIT.MART.DIM_KUNDE d
           ON d.kunde_id = l.kunde_id
          AND l.bestelltag >= d.gueltig_ab
          AND l.bestelltag <  d.gueltig_bis
)
SELECT segment,
       SUM(CASE WHEN reading = 'april'     THEN umsatz ELSE 0 END) AS view_in_april,
       SUM(CASE WHEN reading = 'august'    THEN umsatz ELSE 0 END) AS view_in_august,
       SUM(CASE WHEN reading = 'december'  THEN umsatz ELSE 0 END) AS view_in_december,
       SUM(CASE WHEN reading = 'order_day' THEN umsatz ELSE 0 END) AS segment_on_order_day
FROM   readings
GROUP BY segment
ORDER BY segment;


-- ---------------------------------------------------------------
-- Schritt 3 · Erklärung für das Controlling (4 Minuten)
-- Drei Sätze ohne Fachbegriffe: Was tut der Bericht, warum ändert sich die
-- Zahl, welche Zahl gilt für die Prämien?
-- 1 ...
-- 2 ...
-- 3 ...


-- ---------------------------------------------------------------
-- Schritt 4 · Entscheidung mit Kipppunkt (6 Minuten)
-- Lesart: Segment am Bestelltag oder Segment heute.
-- Bauform: View, Tabelle aus dem nächtlichen Ladelauf, eingefrorene Tabelle
-- je Abschluss oder Dynamic Table.
--                       Lesart   Bauform   kippt, wenn ...
-- Quartalsabschluss     ...      ...       ...
-- Dashboard Vertrieb    ...      ...       ...
