-- Ohne Stornierungen
-- Zuerst allein, dann zu zweit, 7 Minuten
-- Tipps und Lösung: Lösungen/tag07_sql/uebung-1_ohne-stornierungen.md

-- ---------------------------------------------------------------
-- Ausgangslage
-- Das Controlling bereitet den Jahresabschluss vor und fragt per Ticket:
-- Wie viele Bestellungen wurden 2025 nicht storniert, und welcher Umsatz
-- gehört dazu? Bekannt ist, dass der Shop 58'110 Bestellungen geliefert hat,
-- davon 8'657 mit dem Status 'storniert'. Sie arbeiten mit
-- SHOP.RAW.BESTELLUNG, SHOP.RAW.BESTELLPOSITION und
-- ARBEIT.CORE.BESTELLPOSITION.

-- ---------------------------------------------------------------
-- Aufgabe
-- Welche Bedingung liefert die Zahl, die das Controlling braucht, und was
-- geschieht dabei mit Bestellungen, deren Status fehlt? Notieren Sie Ihre
-- Vorhersagen, die gemessenen Werte und Ihre Entscheidung zu den
-- Bestellungen ohne Status mit einer kurzen Begründung.


-- ---------------------------------------------------------------
-- Schritt 1: Erst vorhersagen, dann ausführen
-- Tragen Sie für jede Spalte eine Zahl ein. Führen Sie die Query erst danach aus.
--   all_orders       ...
--   with_status      ...
--   not_equal        ...   (status <> 'storniert')
--   distinct_from    ...   (status IS DISTINCT FROM 'storniert')
--   negated_equal    ...   (NOT (status = 'storniert'))
SELECT COUNT(*)      AS all_orders,
       COUNT(status) AS with_status,
       SUM(CASE WHEN status <> 'storniert'                 THEN 1 ELSE 0 END) AS not_equal,
       SUM(CASE WHEN status IS DISTINCT FROM 'storniert'   THEN 1 ELSE 0 END) AS distinct_from,
       SUM(CASE WHEN NOT (status = 'storniert')            THEN 1 ELSE 0 END) AS negated_equal
FROM   SHOP.RAW.BESTELLUNG;


-- ---------------------------------------------------------------
-- Schritt 2: Der Umsatz dazu
-- Zwei der drei Bedingungen, diesmal mit Umsatz. ARBEIT.CORE.BESTELLPOSITION
-- führt den Umsatz je Position als Zahl (Core Layer aus Vorbereitung 1).
-- Wie gross ist die Differenz, und woher kommt sie?
SELECT SUM(CASE WHEN b.status IS DISTINCT FROM 'storniert' THEN p.umsatz END) AS revenue_distinct_from,
       SUM(CASE WHEN b.status <> 'storniert'               THEN p.umsatz END) AS revenue_not_equal
FROM   SHOP.RAW.BESTELLUNG b
JOIN   ARBEIT.CORE.BESTELLPOSITION p ON p.bestell_id = b.bestell_id;


-- ---------------------------------------------------------------
-- Schritt 3: Was wissen wir über die Bestellungen ohne Status?
-- Auch jede Position hat einen Status. Was steht bei den Positionen der
-- Bestellungen, deren eigener Status fehlt?
SELECT p.status    AS line_status,
       COUNT(DISTINCT b.bestell_id) AS order_count,
       COUNT(*)    AS line_count
FROM   SHOP.RAW.BESTELLUNG b
JOIN   SHOP.RAW.BESTELLPOSITION p ON p.bestell_id = b.bestell_id
WHERE  b.status IS NULL
GROUP  BY p.status
ORDER  BY order_count DESC;


-- ---------------------------------------------------------------
-- Schritt 4: Entscheidung
-- Zählen die Bestellungen ohne Status zu «nicht storniert»? Welche Bedingung
-- schreiben Sie in die Auswertung, und was vermerken Sie in der Antwort an
-- das Controlling?
-- Ihre Entscheidung: ...
