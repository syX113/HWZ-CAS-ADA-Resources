-- Die Kundendimension nachvollziehen
-- Zuerst allein, dann zu zweit, 13 Minuten
-- Tipps und Lösung: Lösungen/tag07_sql/uebung-4_dim-kunde-nachvollziehen.md

-- ---------------------------------------------------------------
-- Ausgangslage
-- Ein Kollege im Datenteam hat ARBEIT.MART.DIM_KUNDE mit
-- vorbereitung-2_dimensionen.sql gebaut: Type 2 auf segment, je Abzug ein
-- MERGE und danach ein INSERT. Bevor die Fact Table auf die Dimension
-- zeigt, bittet er Sie um ein Review. Sie arbeiten mit
-- ARBEIT.CORE.KUNDE_ABZUG und ARBEIT.MART.DIM_KUNDE.
-- Voraussetzung: vorbereitung-2_dimensionen.sql ist gelaufen.

-- ---------------------------------------------------------------
-- Aufgabe
-- Wie viele Sätze muss die Dimension haben, und halten die vier
-- Assertions? Soll ort ebenfalls Type 2 werden? Notieren Sie Ihre
-- Vorhersage für den Abzug vom 15.7.2025, die Gesamtzahl der Sätze mit
-- Herleitung, die Ergebnisse der vier Assertions und Ihre Entscheidung zu
-- ort.


-- ---------------------------------------------------------------
-- Schritt 1: Den Ladecode lesen
-- Öffnen Sie vorbereitung-2_dimensionen.sql beim Abzug vom 15.7.2025.
-- Welche Zeilen des Abzugs ändert der MERGE (UPDATE), welche fügt er ein
-- (INSERT im MERGE), welche fügt das nachfolgende INSERT ein?
-- MERGE, UPDATE:      Kunden, die ...
-- MERGE, INSERT:      Kunden, die ...
-- danach INSERT:      Kunden, die ...


-- ---------------------------------------------------------------
-- Schritt 2: Mit der Quelle vorhersagen
-- Die beiden Queries zählen in der Quelle, was den MERGE bestimmt.
-- Leiten Sie daraus die drei Zahlen aus Schritt 1 ab.
SELECT COUNT(*) AS new_customers
FROM   ARBEIT.CORE.KUNDE_ABZUG s
WHERE  s.abzug_am = DATE '2025-07-15'
  AND  NOT EXISTS (SELECT 1 FROM ARBEIT.CORE.KUNDE_ABZUG v
                   WHERE  v.abzug_am = DATE '2025-03-15' AND v.kunde_id = s.kunde_id);

SELECT COUNT(*) AS changed_segment
FROM   ARBEIT.CORE.KUNDE_ABZUG s
JOIN   ARBEIT.CORE.KUNDE_ABZUG v
  ON   v.kunde_id = s.kunde_id AND v.abzug_am = DATE '2025-03-15'
WHERE  s.abzug_am = DATE '2025-07-15'
  AND  s.segment IS DISTINCT FROM v.segment;
-- Ihre Vorhersage für den 15.7.2025: UPDATE ..., INSERT im MERGE ..., INSERT danach ...


-- ---------------------------------------------------------------
-- Schritt 3: Gesamtzahl herleiten
-- Bekannt ist: Es gibt 94'043 Kunden, und beim Abzug vom 15.11.2025 wechseln
-- 11'974 das Segment. Wie viele Sätze hat die Dimension, Unknown Member
-- eingeschlossen? Wie viele davon sind aktuell? Rechnen Sie zuerst, dann
-- prüfen Sie mit der Query.
-- Ihre Herleitung: ...
SELECT COUNT(*)                                       AS row_count,
       SUM(CASE WHEN ist_aktuell THEN 1 ELSE 0 END)   AS current_count,
       SUM(CASE WHEN gueltig_bis < DATE '9999-12-31' THEN 1 ELSE 0 END) AS closed_count
FROM   ARBEIT.MART.DIM_KUNDE;

-- Ein Kunde mit drei Versionen
SELECT kunde_sid, kunde_id, segment, gueltig_ab, gueltig_bis, ist_aktuell
FROM   ARBEIT.MART.DIM_KUNDE
WHERE  kunde_id = 'K000325'
ORDER  BY gueltig_ab;


-- ---------------------------------------------------------------
-- Schritt 4: Vier Assertions
-- Jede Query zählt Verletzungen. Hält die Assertion, ist das Ergebnis 0.
-- 1 Genau ein aktueller Satz je Business Key
SELECT COUNT(*) AS violations
FROM  (SELECT kunde_id
       FROM   ARBEIT.MART.DIM_KUNDE
       GROUP  BY kunde_id
       HAVING SUM(CASE WHEN ist_aktuell THEN 1 ELSE 0 END) <> 1);

-- 2 Keine Überschneidung zweier Zeiträume desselben Kunden
SELECT COUNT(*) AS violations
FROM   ARBEIT.MART.DIM_KUNDE a
JOIN   ARBEIT.MART.DIM_KUNDE b
  ON   a.kunde_id = b.kunde_id
 AND   a.kunde_sid <> b.kunde_sid
 AND   a.gueltig_ab < b.gueltig_bis
 AND   b.gueltig_ab < a.gueltig_bis;

-- 3 Keine Lücke: Jede Version endet, wo die nächste beginnt
SELECT COUNT(*) AS violations
FROM  (SELECT kunde_id, gueltig_bis,
              LEAD(gueltig_ab) OVER (PARTITION BY kunde_id ORDER BY gueltig_ab) AS next_start
       FROM   ARBEIT.MART.DIM_KUNDE)
WHERE  next_start IS NOT NULL
  AND  next_start <> gueltig_bis;

-- 4 Kein leerer Zeitraum
SELECT COUNT(*) AS violations
FROM   ARBEIT.MART.DIM_KUNDE
WHERE  gueltig_ab >= gueltig_bis;


-- ---------------------------------------------------------------
-- Schritt 5: Soll ort Type 2 werden?
-- Das Marketing möchte Umzüge erkennen und Kunden in einer neuen Region
-- anschreiben. Eine Kollegin schlägt deshalb vor, auch ort zu
-- historisieren, mit der Bedingung
--   WHEN MATCHED AND (d.segment IS DISTINCT FROM s.segment
--                  OR d.ort     IS DISTINCT FROM s.ort)
-- Die Query zählt die Abzüge, in denen sich nur ort ändert.
-- Notieren Sie vorher, wie viele Umzüge Sie im Datenbestand erwarten.
WITH snapshot AS (
    SELECT kunde_id, abzug_am, segment, ort,
           LAG(segment) OVER (PARTITION BY kunde_id ORDER BY abzug_am) AS previous_segment,
           LAG(ort)     OVER (PARTITION BY kunde_id ORDER BY abzug_am) AS previous_ort,
           ROW_NUMBER() OVER (PARTITION BY kunde_id ORDER BY abzug_am) AS snapshot_nr
    FROM   ARBEIT.CORE.KUNDE_ABZUG
)
SELECT CASE WHEN previous_ort IS NULL THEN 'vorher ohne Ort'
            WHEN ort IS NULL          THEN 'nachher ohne Ort'
            ELSE 'anderer Ort' END    AS change_type,
       COUNT(*)                       AS extra_versions
FROM   snapshot
WHERE  snapshot_nr > 1
  AND  ort IS DISTINCT FROM previous_ort
  AND  segment IS NOT DISTINCT FROM previous_segment
GROUP  BY change_type
ORDER  BY change_type;
-- Ihre Entscheidung zu ort mit Begründung: ...
