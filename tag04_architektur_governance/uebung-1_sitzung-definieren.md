# Sitzung definieren

**Format:** Lücke im Gerüst ergänzen, Einordnung · **Richtzeit:** 10 Minuten

## Situation

Die Geschäftsleitung will im Monatsbericht die Zahl der Sitzungen im Webshop sehen. Für 2025 meldet die Web-Analyse 206'089 Sitzungen, das Shop-Team 184'061. Beide rechnen korrekt:

- **206'089:** Ereignisse je Besucher nach Zeit geordnet; eine neue Sitzung beginnt nach mehr als 30 Minuten ohne Ereignis.
- **184'061:** Anzahl verschiedener `sitzung_id`, die der Tracker des Shops vergibt.

Zwei Ausschnitte aus dem Ereignisstrom, Zeit in UTC:

Besucher V51b9cd1f, alle Ereignisse der sitzung_id S0005d109af

| Zeitpunkt | Ereignisse | sitzung_id |
|---|---|---|
| 25.11.2025, 22:50 bis 22:56 | 6 Ereignisse: kategorie, ansicht, warenkorb, kategorie, ansicht, warenkorb | S0005d109af |
| 26.11.2025, 22:56 | kasse | S0005d109af |

Besucher V0015f087, 23.5.2025

| Zeitpunkt | Ereignisse | Kanal | sitzung_id |
|---|---|---|---|
| 05:37 bis 05:47 | 13 Ereignisse, das letzte ist kasse | Adwords | Sa7364ca459 |
| 05:57 bis 06:12 | 12 Ereignisse | Facebook | S7506cefc1f |

## Fragen

1. Wie viele Sitzungen zählt jede Definition für die beiden Ausschnitte?
2. Ergänzen Sie den Glossareintrag mit der Definition, die Sie für den Bericht an die Geschäftsleitung empfehlen.

   | Feld | Eintrag |
   |---|---|
   | Begriff | Sitzung |
   | Definition | |
   | Abgrenzung | |
   | Berechnung | |
   | Zuständig | |
   | Systeme | Web-Tracking (Ereignisstrom), |
   | Stand | |

3. Bestimmen Sie die Geltungsebene der vier Festlegungen: lokal, domänenweit oder unternehmensweit. Prüffrage: Wer verwendet die Festlegung ausserhalb des eigenen Kreises?

   | Festlegung | Ebene | Begründung |
   |---|---|---|
   | a) Definition «Sitzung» im Monatsbericht an die Geschäftsleitung | | |
   | b) Schwelle, ab der die Web-Analyse eine Sitzung als Bot-Verkehr ausfiltert | | |
   | c) «Search» im Shop und «Adwords» im Web-Tracking gelten als derselbe Kanal | | |
   | d) Farben der Kanäle in einem Dashboard der Web-Analyse | | |

## Ergebnis

Zwei Zahlenpaare, ein ausgefüllter Glossareintrag, vier Einstufungen mit je einem Satz Begründung.
