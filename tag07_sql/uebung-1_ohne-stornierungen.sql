-- Ohne Stornierungen
-- Format: Vorhersage | Richtzeit: 7 Minuten | Sozialform: einzeln, Abgleich zu zweit
-- Tipps und Lösung: Lösungen/tag07_sql/uebung-1_ohne-stornierungen.md

-- ---------------------------------------------------------------
-- Ausgangslage
-- Das Controlling möchte wissen, wie viele Bestellungen 2025 nicht storniert
-- wurden und welcher Umsatz dazugehört. Bekannt ist: 58'110 Bestellungen,
-- davon 8'657 mit Status 'storniert'.

-- ---------------------------------------------------------------
-- Daten
-- SHOP.RAW.BESTELLUNG, SHOP.RAW.BESTELLPOSITION, ARBEIT.CORE.BESTELLPOSITION

-- ---------------------------------------------------------------
-- Frage
-- Welche Bedingung liefert die richtige Zahl, und was geschieht mit den
-- Bestellungen, deren Status fehlt?

-- ---------------------------------------------------------------
-- Ergebnis
-- Ihre Vorhersagen aus Schritt 1, die gemessenen Werte, eine Entscheidung zu
-- den Bestellungen ohne Status mit Begründung.


-- ---------------------------------------------------------------
-- Schritt 1 · Vorhersage, ohne auszuführen
-- Tragen Sie für jede Spalte eine Zahl ein. Erst danach ausführen.
--   all_orders       ...
--   with_status      ...
--   not_equal        ...   (status <> 'storniert')
--   negated_equal    ...   (NOT (status = 'storniert'))
--   distinct_from    ...   (status IS DISTINCT FROM 'storniert')
SELECT COUNT(*)      AS all_orders,
       COUNT(status) AS with_status,
       SUM(CASE WHEN status <> 'storniert'                 THEN 1 ELSE 0 END) AS not_equal,
       SUM(CASE WHEN NOT (status = 'storniert')            THEN 1 ELSE 0 END) AS negated_equal,
       SUM(CASE WHEN status IS DISTINCT FROM 'storniert'   THEN 1 ELSE 0 END) AS distinct_from
FROM   SHOP.RAW.BESTELLUNG;


-- ---------------------------------------------------------------
-- Schritt 2 · Der Umsatz dazu
-- Dieselben zwei Bedingungen, nun mit Umsatz. ARBEIT.CORE.BESTELLPOSITION
-- führt den Umsatz je Position als Zahl (Core Layer, Vorbereitung 1).
-- Wie gross ist die Differenz, und woher kommt sie?
SELECT SUM(CASE WHEN b.status <> 'storniert'               THEN p.umsatz END) AS revenue_not_equal,
       SUM(CASE WHEN b.status IS DISTINCT FROM 'storniert' THEN p.umsatz END) AS revenue_distinct_from
FROM   SHOP.RAW.BESTELLUNG b
JOIN   ARBEIT.CORE.BESTELLPOSITION p ON p.bestell_id = b.bestell_id;


-- ---------------------------------------------------------------
-- Schritt 3 · Was wissen wir über die Bestellungen ohne Status?
-- Auch jede Position trägt einen Status. Was steht bei den Positionen der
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
-- Schritt 4 · Entscheidung
-- Zählen die Bestellungen ohne Status zu «nicht storniert»? Welche Bedingung
-- schreiben Sie in die Auswertung, und was vermerken Sie dazu?
-- Ihre Entscheidung: ...
