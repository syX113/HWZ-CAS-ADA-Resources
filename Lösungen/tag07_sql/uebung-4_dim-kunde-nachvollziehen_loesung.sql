-- Lösung: Die Kundendimension nachvollziehen
-- Format: Code lesen, Vorhersage, Prüfung | Richtzeit: 13 Minuten | Sozialform: einzeln, Abgleich zu zweit
-- Aufgabe: tag07_sql/uebung-4_dim-kunde-nachvollziehen.sql | Tipps und Begründung: Lösungen/tag07_sql/uebung-4_dim-kunde-nachvollziehen.md

-- ---------------------------------------------------------------
-- Kurzfassung
-- Beim Abzug vom 15.7.2025 schliesst der MERGE 10'665 Versionen ab und nimmt
-- 6'331 neue Kunden auf; das INSERT legt 10'665 neue Versionen an.
-- Gesamt: 94'043 + 10'665 + 11'974 + 1 = 116'683 Sätze, 94'044 aktuell.


-- ---------------------------------------------------------------
-- Schritt 2 · Vorhersage mit der Quelle
-- erwartet: 6'331 neue Kunden
SELECT COUNT(*) AS new_customers
FROM   ARBEIT.CORE.KUNDE_ABZUG s
WHERE  s.abzug_am = DATE '2025-07-15'
  AND  NOT EXISTS (SELECT 1 FROM ARBEIT.CORE.KUNDE_ABZUG v
                   WHERE  v.abzug_am = DATE '2025-03-15' AND v.kunde_id = s.kunde_id);

-- erwartet: 10'665 Segmentwechsel
SELECT COUNT(*) AS changed_segment
FROM   ARBEIT.CORE.KUNDE_ABZUG s
JOIN   ARBEIT.CORE.KUNDE_ABZUG v
  ON   v.kunde_id = s.kunde_id AND v.abzug_am = DATE '2025-03-15'
WHERE  s.abzug_am = DATE '2025-07-15'
  AND  s.segment IS DISTINCT FROM v.segment;

-- Prüfung der Vorhersage in der Dimension: abgeschlossene Versionen je Stichtag
-- erwartet: 10'665 am 15.7.2025, 11'974 am 15.11.2025
SELECT gueltig_bis, COUNT(*) AS closed_versions
FROM   ARBEIT.MART.DIM_KUNDE
WHERE  gueltig_bis < DATE '9999-12-31'
GROUP  BY gueltig_bis
ORDER  BY gueltig_bis;


-- ---------------------------------------------------------------
-- Schritt 3 · Gesamtzahl
-- erwartet: 116'683 Sätze, 94'044 aktuell, 22'639 abgeschlossen
SELECT COUNT(*)                                       AS row_count,
       SUM(CASE WHEN ist_aktuell THEN 1 ELSE 0 END)   AS current_count,
       SUM(CASE WHEN gueltig_bis < DATE '9999-12-31' THEN 1 ELSE 0 END) AS closed_count
FROM   ARBEIT.MART.DIM_KUNDE;

-- K000325: neu ab Erfassung 2024-08-31, privat ab 15.7., geschaeft ab 15.11.2025
SELECT kunde_sid, kunde_id, segment, gueltig_ab, gueltig_bis, ist_aktuell
FROM   ARBEIT.MART.DIM_KUNDE
WHERE  kunde_id = 'K000325'
ORDER  BY gueltig_ab;


-- ---------------------------------------------------------------
-- Schritt 4 · Assertions, erwartet je 0
SELECT COUNT(*) AS violations
FROM  (SELECT kunde_id
       FROM   ARBEIT.MART.DIM_KUNDE
       GROUP  BY kunde_id
       HAVING SUM(CASE WHEN ist_aktuell THEN 1 ELSE 0 END) <> 1);

SELECT COUNT(*) AS violations
FROM   ARBEIT.MART.DIM_KUNDE a
JOIN   ARBEIT.MART.DIM_KUNDE b
  ON   a.kunde_id = b.kunde_id
 AND   a.kunde_sid <> b.kunde_sid
 AND   a.gueltig_ab < b.gueltig_bis
 AND   b.gueltig_ab < a.gueltig_bis;

SELECT COUNT(*) AS violations
FROM  (SELECT kunde_id, gueltig_bis,
              LEAD(gueltig_ab) OVER (PARTITION BY kunde_id ORDER BY gueltig_ab) AS next_start
       FROM   ARBEIT.MART.DIM_KUNDE)
WHERE  next_start IS NOT NULL
  AND  next_start <> gueltig_bis;

SELECT COUNT(*) AS violations
FROM   ARBEIT.MART.DIM_KUNDE
WHERE  gueltig_ab >= gueltig_bis;

-- Dieselben Assertions für DIM_ARTIKEL, erwartet je 0
SELECT (SELECT COUNT(*) FROM (SELECT artikel_id FROM ARBEIT.MART.DIM_ARTIKEL
                              GROUP BY artikel_id
                              HAVING SUM(CASE WHEN ist_aktuell THEN 1 ELSE 0 END) <> 1)) AS check_current,
       (SELECT COUNT(*) FROM ARBEIT.MART.DIM_ARTIKEL a
        JOIN ARBEIT.MART.DIM_ARTIKEL b
          ON a.artikel_id = b.artikel_id AND a.artikel_sid <> b.artikel_sid
         AND a.gueltig_ab < b.gueltig_bis AND b.gueltig_ab < a.gueltig_bis)            AS check_overlap,
       (SELECT COUNT(*) FROM (SELECT gueltig_bis,
                                     LEAD(gueltig_ab) OVER (PARTITION BY artikel_id
                                                            ORDER BY gueltig_ab) AS next_start
                              FROM ARBEIT.MART.DIM_ARTIKEL)
        WHERE next_start IS NOT NULL AND next_start <> gueltig_bis)                  AS check_gap,
       (SELECT COUNT(*) FROM ARBEIT.MART.DIM_ARTIKEL WHERE gueltig_ab >= gueltig_bis) AS check_empty;


-- ---------------------------------------------------------------
-- Schritt 5 · ort als Type 2
-- erwartet: 235 zusätzliche Versionen (vorher ohne Ort 120, nachher ohne Ort
-- 115), kein einziger Wechsel zwischen zwei bekannten Orten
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
