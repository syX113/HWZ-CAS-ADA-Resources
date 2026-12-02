# Session definieren

| Format | Richtzeit | Sozialform |
|---|---|---|
| Lücke im Gerüst ergänzen, Einordnung | 10 Minuten | Zweiergruppen |

## Ausgangslage

Die Geschäftsleitung will im Monatsbericht die Zahl der Sessions im Webshop sehen. Für 2025 meldet die Web-Analyse 206'089 Sessions, das Shop-Team 184'061. Beide rechnen korrekt:

- **206'089:** Events je Besucher nach Zeit geordnet; eine neue Session beginnt nach mehr als 30 Minuten ohne Event.
- **184'061:** Anzahl verschiedener `sitzung_id`, die der Tracker des Shops vergibt.

## Material

Zwei Ausschnitte aus dem Event Stream, Zeit in UTC.

### Besucher V51b9cd1f, alle Events der sitzung_id S0005d109af

| Zeitpunkt | Events | sitzung_id |
|---|---|---|
| 25.11.2025, 22:50 bis 22:56 | 6 Events: kategorie, ansicht, warenkorb, kategorie, ansicht, warenkorb | S0005d109af |
| 26.11.2025, 22:56 | kasse | S0005d109af |

### Besucher V0015f087, 23.5.2025

| Zeitpunkt | Events | Kanal | sitzung_id |
|---|---|---|---|
| 05:37 bis 05:47 | 13 Events, das letzte ist kasse | Adwords | Sa7364ca459 |
| 05:57 bis 06:12 | 12 Events | Facebook | S7506cefc1f |

### Gerüst für den Glossareintrag

| Feld | Eintrag |
|---|---|
| Begriff | Session |
| Definition | |
| Abgrenzung | |
| Berechnung | |
| Zuständig | |
| Systeme | Web-Tracking (Event Stream), |
| Stand | |

### Vier Festlegungen

| Festlegung | Ebene | Begründung |
|---|---|---|
| a) Definition «Session» im Monatsbericht an die Geschäftsleitung | | |
| b) Schwelle, ab der die Web-Analyse eine Session als Bot-Traffic ausfiltert | | |
| c) «Search» im Shop und «Adwords» im Web-Tracking gelten als derselbe Kanal | | |
| d) Farben der Kanäle in einem Dashboard der Web-Analyse | | |

## Aufgabe

1. Wie viele Sessions zählt jede Definition für die beiden Ausschnitte?
2. Ergänzen Sie den Glossareintrag mit der Definition, die Sie für den Bericht an die Geschäftsleitung empfehlen.
3. Bestimmen Sie die Geltungsebene der vier Festlegungen: lokal, domänenweit oder unternehmensweit. Prüffrage: Wer verwendet die Festlegung ausserhalb des eigenen Kreises?

## Ergebnis

Zwei Zahlenpaare, ein ausgefüllter Glossareintrag, vier Einstufungen mit je einem Satz Begründung.

> [!TIP]
> Tipps und Lösung: [Lösungen/tag04_architektur_governance/uebung-1_session-definieren.md](../Lösungen/tag04_architektur_governance/uebung-1_session-definieren.md)
