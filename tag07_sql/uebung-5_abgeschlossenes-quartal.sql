-- Ein abgeschlossenes Quartal
-- Zu zweit, 15 Minuten, danach 10 Minuten im Plenum
-- Tipps und Lösung: Lösungen/tag07_sql/uebung-5_abgeschlossenes-quartal.md

-- ---------------------------------------------------------------
-- Ausgangslage
-- Das Controlling hat im April den Umsatz des ersten Quartals je
-- Kundensegment abgeschlossen; die Prämien im Vertrieb hängen daran. Der
-- Bericht ist eine View, die jede Bestellung mit dem Segment aus dem
-- neuesten CRM-Abzug verbindet. Im August zeigt dieselbe View für «neu» 0.00
-- statt 137'086.06, und das Controlling fragt per Mail, was passiert ist.
-- Zugleich wünscht der Vertrieb ein Dashboard «Umsatz je Segment und
-- Monat», das 40 Personen jeden Morgen öffnen; der Stand des Vortags genügt.
--
-- So ist der Bericht gebaut (nur lesen, nicht ausführen):
--   SELECT COALESCE(k.segment, 'UNBEKANNT') AS segment, SUM(p.umsatz) AS revenue
--   FROM   ARBEIT.CORE.BESTELLPOSITION p
--   JOIN   ARBEIT.CORE.BESTELLUNG b ON b.bestell_id = p.bestell_id
--   LEFT JOIN ARBEIT.CORE.KUNDE k ON k.kunde_id = b.kunde_id   -- neuester Abzug
--   WHERE  b.status IS DISTINCT FROM 'storniert'
--     AND  b.bestelltag < DATE '2025-04-01'
--   GROUP BY 1
--
-- Sie arbeiten mit ARBEIT.CORE.BESTELLUNG, ARBEIT.CORE.BESTELLPOSITION,
-- ARBEIT.CORE.KUNDE_ABZUG und ARBEIT.MART.DIM_KUNDE.

-- ---------------------------------------------------------------
-- Aufgabe
-- Welche Zahl gilt für die Prämien, und wie bauen Sie die beiden Berichte?
-- Formulieren Sie drei Sätze an das Controlling. Legen Sie für jeden Bericht
-- die Lesart des Segments und die Bauform fest, begründen Sie beides und
-- nennen Sie eine Bedingung, unter der Sie anders entscheiden würden. Es
-- gibt mehr als eine vertretbare Lösung.


-- ---------------------------------------------------------------
-- Schritt 1: Erwartung notieren
-- a) Ändert sich die Summe des Quartals zwischen April und August?
-- b) Wohin wandern die 137'086.06 von «neu»?
-- c) Bleibt die Lesart «Segment am Bestelltag» aus DIM_KUNDE seit April
--    unverändert?
-- ...


-- ---------------------------------------------------------------
-- Schritt 2: Prüfung
-- Dasselbe Quartal, viermal gelesen: mit dem Abzug, der beim Abruf im April,
-- im August und im Dezember der neueste war, und mit der Version, die am
-- Bestelltag galt (DIM_KUNDE, Type 2, halboffener Zeitraum).
-- Die CTE q1_lines hat eine Zeile je Position einer nicht stornierten
-- Bestellung im ersten Quartal.
WITH q1_lines AS (
    SELECT b.kunde_id, b.bestelltag, p.umsatz
    FROM   ARBEIT.CORE.BESTELLPOSITION p
    JOIN   ARBEIT.CORE.BESTELLUNG b ON b.bestell_id = p.bestell_id
    WHERE  b.status IS DISTINCT FROM 'storniert'
      AND  b.bestelltag < DATE '2025-04-01'
),
-- readings: eine Zeile je Position und Lesart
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
-- Schritt 3: Antwort an das Controlling
-- Schreiben Sie drei Sätze ohne Fachbegriffe: Was tut der Bericht, warum
-- ändert sich die Zahl, und welche Zahl gilt für die Prämien?
-- 1 ...
-- 2 ...
-- 3 ...


-- ---------------------------------------------------------------
-- Schritt 4: Entscheidung
-- Lesart: Segment am Bestelltag oder Segment heute.
-- Bauform: View, Tabelle aus dem nächtlichen Ladelauf, eingefrorene Tabelle
-- je Abschluss oder Dynamic Table.
-- Ab wann würden Sie anders entscheiden? Nennen Sie eine Bedingung, die
-- sich prüfen lässt.
--                       Lesart   Bauform   anders, wenn ...
-- Quartalsabschluss     ...      ...       ...
-- Dashboard Vertrieb    ...      ...       ...
