-- Lösung: Wie viele Kunden haben wir?
-- Format: Grain bestimmen | Richtzeit: 8 Minuten | Sozialform: einzeln, Abgleich zu zweit
-- Aufgabe: tag07_sql/uebung-1_wie-viele-kunden.sql | Tipps und Begründung: Lösungen/tag07_sql/uebung-1_wie-viele-kunden.md

-- ---------------------------------------------------------------
-- Kurzfassung
-- Grain von CRM.RAW.KUNDE: eine Zeile je Abzug und Kunde, dazu Dubletten
-- innerhalb eines Abzugs. Die Antwort an Marketing lautet 94'043.


-- ---------------------------------------------------------------
-- Schritt 2 · Zeilen und verschiedene Werte
-- erwartet: 262'878 Zeilen, 3 Abzüge, 94'043 Kunden, 262'764 Paare aus Abzug und Kunde
SELECT COUNT(*)                   AS row_count,
       COUNT(DISTINCT quelldatei) AS snapshot_count,
       COUNT(DISTINCT kunde_id)   AS customer_count,
       (SELECT COUNT(*)
        FROM  (SELECT DISTINCT quelldatei, kunde_id
               FROM   CRM.RAW.KUNDE)) AS snapshot_customer_count
FROM   CRM.RAW.KUNDE;


-- ---------------------------------------------------------------
-- Schritt 3 · Je Abzug
-- erwartet: 81'232/81'195, 87'564/87'526, 94'082/94'043; Differenz 37, 38, 39
SELECT quelldatei,
       COUNT(*)                            AS row_count,
       COUNT(DISTINCT kunde_id)            AS customer_count,
       COUNT(*) - COUNT(DISTINCT kunde_id) AS duplicate_rows
FROM   CRM.RAW.KUNDE
GROUP  BY quelldatei
ORDER  BY quelldatei;


-- ---------------------------------------------------------------
-- Schritt 4 · Dubletten: gleicher Kunde, Name einmal in Grossbuchstaben
-- erwartet: 114 Dublettenzeilen, alle mit Namen in Grossbuchstaben, 39 Kunden
SELECT COUNT(*)                 AS duplicate_rows,
       COUNT(DISTINCT kunde_id) AS customer_count
FROM  (SELECT quelldatei, kunde_id, name
       FROM   CRM.RAW.KUNDE
       QUALIFY ROW_NUMBER() OVER (
                   PARTITION BY quelldatei, kunde_id
                   ORDER BY CASE WHEN name = UPPER(name) THEN 1 ELSE 0 END, name) > 1)
WHERE  name = UPPER(name);


-- ---------------------------------------------------------------
-- Zusatz · Dubletten entfernen
-- erwartet: 262'764 Zeilen, eine je Abzug und Kunde
SELECT COUNT(*) AS row_count
FROM  (SELECT quelldatei, kunde_id, name
       FROM   CRM.RAW.KUNDE
       QUALIFY ROW_NUMBER() OVER (
                   PARTITION BY quelldatei, kunde_id
                   ORDER BY CASE WHEN name = UPPER(name) THEN 1 ELSE 0 END, name) = 1);

-- Gegenprobe auf zweitem Weg: der Core Layer
-- erwartet: 94'043
SELECT COUNT(*) AS customer_count
FROM   ARBEIT.CORE.KUNDE;
