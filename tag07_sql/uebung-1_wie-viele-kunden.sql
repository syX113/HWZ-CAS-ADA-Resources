-- Wie viele Kunden haben wir?
-- Zuerst allein, dann zu zweit, 8 Minuten
-- Tipps und Lösung: Lösungen/tag07_sql/uebung-1_wie-viele-kunden.md

-- ---------------------------------------------------------------
-- Ausgangslage
-- Die Leiterin Marketing schreibt am Montag: «Für den Jahresbericht brauche
-- ich die Zahl unserer Kunden per 15.11.2025, bitte bis Freitag.» Im Team
-- kursieren drei Antworten: 262'878, 94'043 und 94'082. Alle drei stammen aus
-- CRM.RAW.KUNDE. In dieser Tabelle liegen die drei Vollabzüge, die das CRM
-- 2025 geliefert hat.

-- ---------------------------------------------------------------
-- Aufgabe
-- Bestimmen Sie, was eine Zeile von CRM.RAW.KUNDE darstellt, was jede der
-- drei Zahlen zählt und welche die Frage beantwortet. Am Ende stehen in
-- Schritt 5 Ihre Notizen zu den drei Zahlen und die Antwort an die Leiterin
-- Marketing.


-- ---------------------------------------------------------------
-- Schritt 1: Zehn Zeilen ansehen
-- Notieren Sie, was eine Zeile der Tabelle darstellt (Grain). Achten Sie auf
-- die Spalte quelldatei.
SELECT *
FROM   CRM.RAW.KUNDE
LIMIT  10;

-- Ihre Vermutung zum Grain: ...


-- ---------------------------------------------------------------
-- Schritt 2: Vermutung prüfen
-- Die Query zählt Zeilen und verschiedene Werte. Notieren Sie vor dem
-- Ausführen, welche der vier Zahlen gleich gross sein müssten, wenn Ihre
-- Vermutung aus Schritt 1 stimmt.
SELECT COUNT(*)                   AS row_count,
       COUNT(DISTINCT quelldatei) AS snapshot_count,
       COUNT(DISTINCT kunde_id)   AS customer_count,
       (SELECT COUNT(*)
        FROM  (SELECT DISTINCT quelldatei, kunde_id
               FROM   CRM.RAW.KUNDE)) AS snapshot_customer_count
FROM   CRM.RAW.KUNDE;


-- ---------------------------------------------------------------
-- Schritt 3: Je Abzug zählen
-- Vergleichen Sie je Abzug die Zeilen mit den verschiedenen Kunden.
SELECT quelldatei,
       COUNT(*)                 AS row_count,
       COUNT(DISTINCT kunde_id) AS customer_count
FROM   CRM.RAW.KUNDE
GROUP  BY quelldatei
ORDER  BY quelldatei;


-- ---------------------------------------------------------------
-- Schritt 4: Die Differenz ansehen
-- Die Query zeigt Kunden, die innerhalb eines Abzugs mehr als einmal
-- vorkommen. Worin unterscheiden sich ihre Zeilen?
SELECT k.quelldatei, k.kunde_id, k.name, k.email, k.segment
FROM   CRM.RAW.KUNDE k
JOIN  (SELECT quelldatei, kunde_id
       FROM   CRM.RAW.KUNDE
       GROUP  BY quelldatei, kunde_id
       HAVING COUNT(*) > 1) d
  ON   d.quelldatei = k.quelldatei
 AND   d.kunde_id   = k.kunde_id
ORDER  BY k.kunde_id, k.quelldatei
LIMIT  12;


-- ---------------------------------------------------------------
-- Schritt 5: Antwort
-- Notieren Sie zu jeder Zahl, was sie zählt:
--   262'878 ...
--    94'043 ...
--    94'082 ...
-- Antwort an die Leiterin Marketing: ...


-- ---------------------------------------------------------------
-- Zusatzaufgabe: Dubletten mit einer Window Function entfernen
-- Ergänzen Sie die Sortierung so, dass je Abzug und Kunde die Zeile mit der
-- normalen Schreibweise des Namens die Nummer 1 erhält. Es sollen so viele
-- Zeilen herauskommen, wie snapshot_customer_count in Schritt 2 zeigt.
SELECT COUNT(*) AS row_count
FROM  (SELECT quelldatei, kunde_id, name
       FROM   CRM.RAW.KUNDE
       QUALIFY ROW_NUMBER() OVER (
                   PARTITION BY quelldatei, kunde_id
                   ORDER BY ???) = 1);
