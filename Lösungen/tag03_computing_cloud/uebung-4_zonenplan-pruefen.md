# Zonenplan prüfen

Aufgabe: [tag03_computing_cloud/uebung-4_zonenplan-pruefen.md](../../tag03_computing_cloud/uebung-4_zonenplan-pruefen.md)

<details>
<summary><strong>Tipp 1</strong></summary>

Prüfen Sie jede Zeile mit drei Fragen: Verändert die Behandlung eine Lieferung
in Bronze? Bereinigt sie in Gold etwas, das alle Nutzungen brauchen? Verdichtet
sie in Silver? Lautet eine Antwort Ja, ist eine Zonenregel verletzt.

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

Drei Zeilen sind falsch: 1, 2 und 4. Zu Frage 2: Wie behandelt der andere
Bericht die 12 Positionen mit Dezimalkomma?

</details>

<details>
<summary><strong>Lösung</strong></summary>

### 1. Prüfung des Plans

| Nr. | Urteil | richtige Zone |
|---:|---|---|
| 1 | falsch | Bronze behält die Datei, Silver kennzeichnet die Lücke |
| 2 | falsch | Silver |
| 3 | richtig | Silver |
| 4 | falsch | Bronze behält die Events, Silver wendet den Ladeschnitt an |
| 5 | richtig | Silver |
| 6 | richtig | Gold |

- Zeile 1: Bronze behält auch die leere Datei, denn sie belegt, was geliefert
  wurde. Der Ladelauf muss mit 0 Byte umgehen können. In Silver wird der Tag als
  Lieferlücke gekennzeichnet, die 124 Positionen werden als verwaist markiert,
  und das Datenteam fordert die Datei beim Shop nach.
- Zeile 2: Das Dezimalkomma wird in Silver in eine Zahl umgewandelt (typisiert).
  Dann rechnen alle Berichte mit denselben Werten.
- Zeile 3: Ohne Dubletten wollen alle Nutzungen rechnen, also gehört das
  Entfernen nach Silver.
- Zeile 4: Der Ladeschnitt ist eine fachliche Regel und gehört nach Silver. Die
  250 Events zählen nicht zu 2025, werden aber für 2026 gebraucht. Werden sie
  beim Laden verworfen, sind sie weg.
- Zeile 5: Auch der Platzhalter gilt für alle Nutzungen. 1'465 dieser
  Bestellungen stammen vom 17.11. bis 31.12. von Kundennummern, die noch in
  keinem Abzug stehen, weil der letzte vom 15.11. ist. Die übrigen 30 haben
  Nummern ausserhalb des Nummernkreises des CRM (K000001 bis K100000).
- Zeile 6: Der Bestand am Monatsende ist eine Verdichtung für einen bestimmten
  Bericht. Genau dafür ist Gold da. Die Auswertung baut auf dem bereinigten
  Tagesbestand in Silver auf.

### 2. Die Differenz zwischen den beiden Berichten

4'299'423.38 minus 4'298'437.86 ergibt 985.52 CHF. Das ist der Umsatz der 12
Positionen mit Dezimalkomma. Der Umsatzbericht lässt sie weg, der andere Bericht
wandelt sie um. Solange jeder Gold-Bericht selbst bereinigt, zeigen sie für
dieselbe Frage verschiedene Zahlen; mit einer gemeinsamen Regel in Silver kann das
nicht passieren.

### 3. Zone und Modellierungsansatz

| Anforderung | Zone | Ansatz | Grund |
|---|---|---|---|
| (a) 200 Merkmale je Kunde | Gold | One Big Table | eine Zeile je Kunde, eine Spalte je Merkmal, so wie das Prognosemodell sie liest |
| (b) Nachweis gegenüber der Revision | Silver, dazu Bronze als Archiv der Lieferungen | Data Vault | jeder Satellite hält Quelle und Ladezeitpunkt fest |
| (c) Umsatz je Kategorie und Monat | Gold | dimensional | eine Fact Table der Positionen mit den Dimensionen Artikel, samt Kategorie, und Datum |

3NF kommt hier nicht vor. Sie passt, wenn in Silver überlappende Quellen integriert
werden, etwa die Kunden aus Shop und CRM.

</details>
