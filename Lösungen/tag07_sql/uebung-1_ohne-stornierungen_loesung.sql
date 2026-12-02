-- Lösung: Ohne Stornierungen
-- Format: Vorhersage | Richtzeit: 7 Minuten | Sozialform: einzeln, Abgleich zu zweit
-- Aufgabe: tag07_sql/uebung-1_ohne-stornierungen.sql | Tipps und Begründung: Lösungen/tag07_sql/uebung-1_ohne-stornierungen.md

-- ---------------------------------------------------------------
-- Kurzfassung
-- <> und NOT (=) verlieren die 25 Bestellungen ohne Status, IS DISTINCT FROM
-- behält sie. Welche Bedingung richtig ist, entscheidet die Frage.


-- ---------------------------------------------------------------
-- Schritt 1 · Zählungen
-- erwartet: 58'110 · 58'085 · 49'428 · 49'428 · 49'453
SELECT COUNT(*)      AS all_orders,
       COUNT(status) AS with_status,
       SUM(CASE WHEN status <> 'storniert'               THEN 1 ELSE 0 END) AS not_equal,
       SUM(CASE WHEN NOT (status = 'storniert')          THEN 1 ELSE 0 END) AS negated_equal,
       SUM(CASE WHEN status IS DISTINCT FROM 'storniert' THEN 1 ELSE 0 END) AS distinct_from
FROM   SHOP.RAW.BESTELLUNG;


-- ---------------------------------------------------------------
-- Schritt 2 · Umsatz
-- erwartet: 4'297'460.03 gegenüber 4'299'423.38, Differenz 1'963.35
SELECT SUM(CASE WHEN b.status <> 'storniert'               THEN p.umsatz END) AS revenue_not_equal,
       SUM(CASE WHEN b.status IS DISTINCT FROM 'storniert' THEN p.umsatz END) AS revenue_distinct_from,
       SUM(CASE WHEN b.status IS NULL                      THEN p.umsatz END) AS revenue_without_status
FROM   SHOP.RAW.BESTELLUNG b
JOIN   ARBEIT.CORE.BESTELLPOSITION p ON p.bestell_id = b.bestell_id;


-- ---------------------------------------------------------------
-- Schritt 3 · Status der Positionen bei Bestellungen ohne Status
-- erwartet: abgeschlossen 8 Bestellungen, offen 7, retourniert 5,
--           versandt 4, storniert 1 (B0121257); 31 Positionen
SELECT p.status                     AS line_status,
       COUNT(DISTINCT b.bestell_id) AS order_count,
       COUNT(*)                     AS line_count
FROM   SHOP.RAW.BESTELLUNG b
JOIN   SHOP.RAW.BESTELLPOSITION p ON p.bestell_id = b.bestell_id
WHERE  b.status IS NULL
GROUP  BY p.status
ORDER  BY order_count DESC, line_status;


-- ---------------------------------------------------------------
-- Schritt 4 · Die eine Bestellung, deren Positionen storniert sind
-- erwartet: B0121257 mit einer Position
SELECT b.bestell_id, b.bestelldatum, p.position_nr, p.status AS line_status, p.einzelpreis
FROM   SHOP.RAW.BESTELLUNG b
JOIN   SHOP.RAW.BESTELLPOSITION p ON p.bestell_id = b.bestell_id
WHERE  b.status IS NULL
  AND  p.status = 'storniert';
