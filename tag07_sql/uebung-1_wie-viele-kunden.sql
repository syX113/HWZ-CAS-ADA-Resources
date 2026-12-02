-- Wie viele Kunden haben wir?
-- Format: Grain bestimmen | Richtzeit: 8 Minuten | Sozialform: einzeln, Abgleich zu zweit
-- Tipps und Lösung: Lösungen/tag07_sql/uebung-1_wie-viele-kunden.md

-- ---------------------------------------------------------------
-- Ausgangslage
-- Die Leiterin Marketing braucht für den Jahresbericht die Zahl der Kunden,
-- Stand 15.11.2025. Im Team kursieren drei Antworten: 262'878, 94'082 und
-- 94'043. Alle drei stammen aus derselben Tabelle CRM.RAW.KUNDE.

-- ---------------------------------------------------------------
-- Daten
-- CRM.RAW.KUNDE

-- ---------------------------------------------------------------
-- Frage
-- Was zählt jede der drei Zahlen, und welche beantwortet die Frage?

-- ---------------------------------------------------------------
-- Ergebnis
-- Ein Satz zum Grain von CRM.RAW.KUNDE, je Zahl ein Satz, was sie zählt,
-- und Ihre Antwort an die Leiterin Marketing.


-- ---------------------------------------------------------------
-- Schritt 1 · Vor dem Ausführen
-- Sehen Sie sich zehn Zeilen an. Notieren Sie, was eine Zeile der Tabelle
-- darstellt (Grain). Achten Sie auf die Spalte quelldatei.
SELECT *
FROM   CRM.RAW.KUNDE
LIMIT  10;

-- Ihre Vermutung zum Grain: ...


-- ---------------------------------------------------------------
-- Schritt 2 · Vermutung prüfen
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
-- Schritt 3 · Je Abzug zählen
-- Vergleichen Sie je Abzug die Zeilen mit den verschiedenen Kunden.
SELECT quelldatei,
       COUNT(*)                 AS row_count,
       COUNT(DISTINCT kunde_id) AS customer_count
FROM   CRM.RAW.KUNDE
GROUP  BY quelldatei
ORDER  BY quelldatei;


-- ---------------------------------------------------------------
-- Schritt 4 · Die Differenz ansehen
-- Zeigen Sie die Kunden, die innerhalb eines Abzugs mehr als einmal
-- vorkommen. Worin unterscheiden sich die beiden Zeilen?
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
-- Schritt 5 · Antwort
-- Notieren Sie je Zahl, was sie zählt:
--   262'878 ...
--    94'082 ...
--    94'043 ...
-- Antwort an die Leiterin Marketing: ...


-- ---------------------------------------------------------------
-- Zusatz für Schnelle · Dubletten mit einer Window Function entfernen
-- Ergänzen Sie die Sortierung so, dass je Abzug und Kunde die Zeile mit
-- normaler Schreibweise des Namens die Nummer 1 erhält. Erwartet sind so
-- viele Zeilen wie snapshot_customer_count aus Schritt 2.
SELECT COUNT(*) AS row_count
FROM  (SELECT quelldatei, kunde_id, name
       FROM   CRM.RAW.KUNDE
       QUALIFY ROW_NUMBER() OVER (
                   PARTITION BY quelldatei, kunde_id
                   ORDER BY ???) = 1);
