-- Lösung: Wie viele Kunden haben wir?
-- Zuerst allein, dann zu zweit, 8 Minuten
-- Aufgabe: tag07_sql/uebung-1_wie-viele-kunden.sql
-- Tipps und Erläuterungen: Lösungen/tag07_sql/uebung-1_wie-viele-kunden.md

-- ---------------------------------------------------------------
-- Kurzfassung
-- Eine Zeile von CRM.RAW.KUNDE ist ein Kunde in einem Abzug. Innerhalb der
-- Abzüge gibt es Dubletten. Die Antwort an Marketing lautet 94'043.


-- ---------------------------------------------------------------
-- Schritt 2: Zeilen und verschiedene Werte
-- erwartet: 262'878 Zeilen, 3 Abzüge, 94'043 Kunden, 262'764 Paare aus Abzug und Kunde
SELECT COUNT(*)                   AS row_count,
       COUNT(DISTINCT quelldatei) AS snapshot_count,
       COUNT(DISTINCT kunde_id)   AS customer_count,
       (SELECT COUNT(*)
        FROM  (SELECT DISTINCT quelldatei, kunde_id
               FROM   CRM.RAW.KUNDE)) AS snapshot_customer_count
FROM   CRM.RAW.KUNDE;


-- ---------------------------------------------------------------
-- Schritt 3: Je Abzug
-- erwartet: 81'232 und 81'195, 87'564 und 87'526, 94'082 und 94'043;
-- Differenz 37, 38 und 39
SELECT quelldatei,
       COUNT(*)                            AS row_count,
       COUNT(DISTINCT kunde_id)            AS customer_count,
       COUNT(*) - COUNT(DISTINCT kunde_id) AS duplicate_rows
FROM   CRM.RAW.KUNDE
GROUP  BY quelldatei
ORDER  BY quelldatei;


-- ---------------------------------------------------------------
-- Schritt 4: Dubletten, gleicher Kunde, Name einmal in Grossbuchstaben
-- erwartet: 114 Dublettenzeilen von 39 Kunden, alle mit Namen in Grossbuchstaben
SELECT COUNT(*)                 AS duplicate_rows,
       COUNT(DISTINCT kunde_id) AS customer_count
FROM  (SELECT quelldatei, kunde_id, name
       FROM   CRM.RAW.KUNDE
       QUALIFY ROW_NUMBER() OVER (
                   PARTITION BY quelldatei, kunde_id
                   ORDER BY CASE WHEN name = UPPER(name) THEN 1 ELSE 0 END, name) > 1)
WHERE  name = UPPER(name);


-- ---------------------------------------------------------------
-- Zusatzaufgabe: Dubletten entfernen
-- erwartet: 262'764 Zeilen, eine je Abzug und Kunde
SELECT COUNT(*) AS row_count
FROM  (SELECT quelldatei, kunde_id, name
       FROM   CRM.RAW.KUNDE
       QUALIFY ROW_NUMBER() OVER (
                   PARTITION BY quelldatei, kunde_id
                   ORDER BY CASE WHEN name = UPPER(name) THEN 1 ELSE 0 END, name) = 1);

-- Zweiter Weg zur selben Zahl: der Core Layer
-- erwartet: 94'043
SELECT COUNT(*) AS customer_count
FROM   ARBEIT.CORE.KUNDE;
