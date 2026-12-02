# Session definieren

Zu zweit, 10 Minuten.

## Ausgangslage

Die Geschäftsleitung will ab dem Monatsbericht Februar die Zahl der Sessions im Webshop sehen. Für 2025 meldet die Web-Analyse 206'089 Sessions, das Shop-Team 184'061. Beide rechnen korrekt:

- 206'089: Events je Besucher nach Zeit geordnet; eine neue Session beginnt nach mehr als 30 Minuten ohne Event.
- 184'061: Anzahl verschiedener `sitzung_id`, die der Tracker des Shops vergibt.

Die Leitung E-Commerce bittet Sie, bis Ende Januar einen Glossareintrag für den Bericht vorzuschlagen und zu klären, auf welcher Ebene über vier Festlegungen entschieden wird.

## Unterlagen

Zwei Ausschnitte aus dem Event Stream, Zeit in UTC.

### Besucher V51b9cd1f, alle Events der sitzung_id S0005d109af

| Zeitpunkt | Events | sitzung_id |
|---|---|---|
| 25.11.2025, 22.50 bis 22.56 Uhr | 6 Events: kategorie, ansicht, warenkorb, kategorie, ansicht, warenkorb | S0005d109af |
| 26.11.2025, 22.56 Uhr | kasse | S0005d109af |

### Besucher V0015f087, 23.5.2025

| Zeitpunkt | Events | Kanal | sitzung_id |
|---|---|---|---|
| 5.37 bis 5.47 Uhr | 13 Events, das letzte ist kasse | Adwords | Sa7364ca459 |
| 5.57 bis 6.12 Uhr | 12 Events | Facebook | S7506cefc1f |

### Was über den Event Stream bekannt ist

- Das Web-Tracking liefert eine Erstlieferung und drei Nachlieferungen. 1'500 Events stehen in der Erstlieferung und noch einmal in einer Nachlieferung, mit derselben `event_id` und gleichem Inhalt.
- Die Nachlieferungen enthalten auch 250 Events aus dem Januar 2026.
- 2025 hatten 143'698 verschiedene Besucher mindestens ein Event.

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
| b) Ab wann ein Warenkorb als abgebrochen gilt; das Shop-Team verschickt danach eine Erinnerungsmail, die Web-Analyse wertet die Abbrüche aus, beide Teams gehören zum Bereich E-Commerce | | |
| c) Farben der Kanäle in einem Dashboard der Web-Analyse | | |
| d) «Search» im Shop und «Adwords» im Web-Tracking gelten als derselbe Kanal; das Controlling berichtet den Umsatz je Kanal, das Marketing plant damit seine Kampagnen | | |

## Aufgabe

1. Weshalb zählen die beiden Definitionen verschieden? Zeigen Sie es an den beiden Ausschnitten.
2. Füllen Sie den Glossareintrag mit der Definition aus, die Sie für den Bericht an die Geschäftsleitung empfehlen.
3. Bestimmen Sie für die vier Festlegungen die Geltungsebene: lokal, domänenweit oder unternehmensweit. Fragen Sie dazu: Wer verwendet die Festlegung ausserhalb des eigenen Kreises?

Begründen Sie jede Einstufung mit einem Satz.

> [!TIP]
> Tipps und Lösung: [Lösungen/tag04_architektur_governance/uebung-1_session-definieren.md](../Lösungen/tag04_architektur_governance/uebung-1_session-definieren.md)
