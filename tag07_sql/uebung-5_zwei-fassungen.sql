-- Zwei Fassungen, ein Ergebnis
-- Zu zweit, 6 Minuten, danach 4 Minuten im Plenum
-- Tipps und Lösung: Lösungen/tag07_sql/uebung-5_zwei-fassungen.md

-- ---------------------------------------------------------------
-- Ausgangslage
-- Der Monatsbericht März zeigt den Umsatz je Kategorie. Er soll künftig
-- jede Nacht automatisch laufen, auf einer Fact Table, die mit jedem Monat
-- wächst. Zwei Kolleginnen haben je eine Fassung geschrieben, Fassung A und
-- Fassung B. Das Datenteam muss entscheiden, welche in den nächtlichen Lauf
-- kommt. Je mehr Snowflake liest, desto länger läuft das Warehouse, und
-- diese Laufzeit kostet Credits. Sie arbeiten mit
-- ARBEIT.MART.FAKT_BESTELLUNG, ARBEIT.MART.DIM_DATUM,
-- ARBEIT.MART.DIM_KUNDE und ARBEIT.MART.DIM_ARTIKEL.

-- ---------------------------------------------------------------
-- Aufgabe
-- Liefern beide Fassungen dasselbe? Welche Fassung lässt Snowflake weniger
-- lesen, und an welcher Stelle? Notieren Sie das Ergebnis des Vergleichs,
-- zu jeder Fassung die Hebel, die sie verletzt, und, wenn Sie in Snowflake
-- arbeiten, die Angaben aus dem Query Profile.


-- ---------------------------------------------------------------
-- Zwischenstand
-- Falls Sie die Fact Table noch nicht geladen haben, legt dieses Statement
-- sie an. Eine vorhandene Tabelle bleibt unverändert.
CREATE TABLE IF NOT EXISTS ARBEIT.MART.FAKT_BESTELLUNG AS
SELECT d.datum_sid,
       COALESCE(k.kunde_sid, -1)   AS kunde_sid,
       COALESCE(a.artikel_sid, -1) AS artikel_sid,
       b.bestell_id, p.position_nr, b.kanal, p.menge, p.umsatz
FROM   ARBEIT.CORE.BESTELLPOSITION p
JOIN   ARBEIT.CORE.BESTELLUNG b ON b.bestell_id = p.bestell_id
JOIN   ARBEIT.MART.DIM_DATUM d  ON d.datum = b.bestelltag
LEFT JOIN ARBEIT.MART.DIM_KUNDE k
       ON k.kunde_id = b.kunde_id
      AND b.bestelltag >= k.gueltig_ab AND b.bestelltag < k.gueltig_bis
LEFT JOIN ARBEIT.MART.DIM_ARTIKEL a
       ON a.artikel_id = p.artikel_id
      AND b.bestelltag >= a.gueltig_ab AND b.bestelltag < a.gueltig_bis
WHERE  b.status IS DISTINCT FROM 'storniert';


-- ---------------------------------------------------------------
-- Nur in Snowflake
-- Ohne diese Zeile beantwortet Snowflake eine wiederholte Query aus dem
-- Result Cache, und das Query Profile zeigt keinen Scan.
ALTER SESSION SET USE_CACHED_RESULT = FALSE;


-- ---------------------------------------------------------------
-- Fassung A
WITH fact AS (
    SELECT * FROM ARBEIT.MART.FAKT_BESTELLUNG
)
SELECT a.kategorie,
       SUM(f.umsatz) AS revenue
FROM   fact f
JOIN   ARBEIT.MART.DIM_DATUM d   ON d.datum_sid = f.datum_sid
JOIN   ARBEIT.MART.DIM_KUNDE k   ON k.kunde_sid = f.kunde_sid
JOIN   ARBEIT.MART.DIM_ARTIKEL a ON a.artikel_sid = f.artikel_sid
WHERE  YEAR(d.datum) = 2025 AND MONTH(d.datum) = 3
GROUP  BY a.kategorie
ORDER  BY revenue DESC;


-- ---------------------------------------------------------------
-- Fassung B
WITH march AS (
    SELECT f.artikel_sid, SUM(f.umsatz) AS revenue
    FROM   ARBEIT.MART.FAKT_BESTELLUNG f
    WHERE  f.datum_sid BETWEEN 20250301 AND 20250331
    GROUP  BY f.artikel_sid
)
SELECT a.kategorie,
       SUM(m.revenue) AS revenue
FROM   march m
JOIN   ARBEIT.MART.DIM_ARTIKEL a ON a.artikel_sid = m.artikel_sid
GROUP  BY a.kategorie
ORDER  BY revenue DESC;


-- ---------------------------------------------------------------
-- Schritt 1: Erwartung notieren
-- Liefern A und B dieselben Zeilen? Kann der JOIN mit DIM_KUNDE in A Zeilen
-- verlieren oder vervielfachen? Begründen Sie mit dem Unknown Member -1.
-- Ihre Vorhersage: ...


-- ---------------------------------------------------------------
-- Schritt 2: Gegenprobe
-- Vergleichen Sie beide Ergebnisse in beide Richtungen. Stimmen sie
-- überein, liefert die Query 0 und 0. Ergänzen Sie die Bedingung ???.
-- Bei 60 Artikeln fehlt die Kategorie; überlegen Sie, was ein Vergleich mit
-- = bei NULL ergibt.
WITH version_a AS (
    SELECT a.kategorie, SUM(f.umsatz) AS revenue
    FROM   ARBEIT.MART.FAKT_BESTELLUNG f
    JOIN   ARBEIT.MART.DIM_DATUM d   ON d.datum_sid = f.datum_sid
    JOIN   ARBEIT.MART.DIM_KUNDE k   ON k.kunde_sid = f.kunde_sid
    JOIN   ARBEIT.MART.DIM_ARTIKEL a ON a.artikel_sid = f.artikel_sid
    WHERE  YEAR(d.datum) = 2025 AND MONTH(d.datum) = 3
    GROUP  BY a.kategorie
),
version_b AS (
    SELECT a.kategorie, SUM(f.umsatz) AS revenue
    FROM   ARBEIT.MART.FAKT_BESTELLUNG f
    JOIN   ARBEIT.MART.DIM_ARTIKEL a ON a.artikel_sid = f.artikel_sid
    WHERE  f.datum_sid BETWEEN 20250301 AND 20250331
    GROUP  BY a.kategorie
)
SELECT (SELECT COUNT(*) FROM version_a)                     AS rows_a,
       (SELECT COUNT(*) FROM version_b)                     AS rows_b,
       (SELECT COUNT(*) FROM version_a x
        WHERE NOT EXISTS (SELECT 1 FROM version_b y
                          WHERE ???
                            AND y.revenue = x.revenue))    AS only_in_a,
       (SELECT COUNT(*) FROM version_b y
        WHERE NOT EXISTS (SELECT 1 FROM version_a x
                          WHERE ???
                            AND x.revenue = y.revenue))    AS only_in_b;


-- ---------------------------------------------------------------
-- Schritt 3: Die vier Hebel
-- Prüfen Sie Fassung A gegen die vier Hebel: gelesene Spalten, gelesene
-- Partitions, Zahl der Zeilen in Joins, Zahl der Joins.
-- Welcher Hebel ist verletzt, welcher nur scheinbar?
-- A: ...
-- B: ...


-- ---------------------------------------------------------------
-- Schritt 4: Query Profile, nur in Snowflake
-- Führen Sie A und B aus und öffnen Sie jeweils das Query Profile (Query
-- History, Query wählen, Query Profile). Notieren Sie für jede Fassung
-- Partitions scanned und Partitions total, Bytes scanned und die Zahl der
-- TableScans.
-- Was zeigt sich bei rund 72'000 Zeilen, was erst bei einer Fact Table mit
-- Millionen Zeilen über mehrere Jahre?
