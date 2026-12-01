# Zonenplan prüfen

<details>
<summary>Tipp 1</summary>

Prüfen Sie jede Zeile mit zwei Fragen: Verändert die Behandlung eine
Lieferung in Bronze? Bereinigt sie etwas in Gold, das alle Nutzungen
brauchen? Beides verletzt eine Zonenregel. Vier Zeilen sind falsch.

</details>

<details>
<summary>Tipp 2</summary>

Falsch sind die Zeilen 1, 2, 4 und 6. Für Frage 2: Wie behandelt der
andere Bericht die 12 Positionen mit Dezimalkomma?

</details>

<details>
<summary>Lösung</summary>

**1. Korrekturen**

| Nr. | Urteil | richtige Zone und Behandlung |
|---|---|---|
| 1 | falsch | Bronze behält auch die leere Datei; sie belegt, was geliefert wurde. Der Ladelauf muss mit 0 Byte umgehen können. In Silber: den Tag als Lieferlücke kennzeichnen, die 124 Positionen als verwaist markieren, die Datei beim Shop nachfordern. |
| 2 | falsch | Silber: Dezimalkomma in eine Zahl umwandeln (typisieren). Dann rechnen alle Berichte mit denselben Werten. Bereinigung in Gold ist die häufigste Regelverletzung. |
| 3 | richtig | |
| 4 | falsch | Bronze verwirft nichts. Der Ladeschnitt ist eine fachliche Regel und gehört nach Silber: Die 250 Ereignisse zählen nicht zu 2025, bleiben aber für 2026 erhalten. |
| 5 | richtig | Hintergrund: 1'465 dieser Bestellungen stammen vom 17.11. bis 31.12. von Kundennummern, die in keinem Abzug stehen; der letzte Abzug ist vom 15.11. Die übrigen 30 tragen Nummern ausserhalb des Nummernkreises im CRM (K000001 bis K100000). |
| 6 | falsch | Silber: die Kursreihe für jeden Tag fortschreiben (letzter verfügbarer Kurs) und so gekennzeichnet ablegen. Die 110 Tage sind 104 Tage an Wochenenden und 6 Bankfeiertage, an denen kein Referenzkurs erscheint. In Gold würde jeder Bericht eine eigene Regel wählen. |

**2. Differenz**

4'299'423.38 minus 4'298'437.86 ergibt 985.52 CHF. Das ist der Umsatz der
Positionen mit Dezimalkomma: Der Umsatzbericht lässt sie weg, der andere
Bericht wandelt sie um. Jeder Gold-Bericht bereinigt nach eigener Regel,
deshalb zeigen beide für dieselbe Frage verschiedene Zahlen. Steht die Regel
einmal in Silber, rechnen beide mit denselben Werten.

**3. Zuordnung**

| Anforderung | Zone | Ansatz |
|---|---|---|
| (a) Nachweis gegenüber der Revision | Silber, dazu Bronze als Archiv der Lieferungen | Data Vault: jeder Satellite hält Quelle und Ladezeitpunkt fest |
| (b) Umsatz je Kategorie und Monat | Gold | dimensional: Faktentabelle der Positionen, Dimensionen Artikel mit Kategorie und Datum |
| (c) 200 Merkmale je Kunde | Gold | One Big Table: eine Zeile je Kunde, eine Spalte je Merkmal |

3NF passt zur Integration überlappender Quellen in Silber, etwa Kunden aus
Shop und CRM. Die Zone legt fest, wo eine Verarbeitung stattfindet, der
Modellierungsansatz, wie die Tabellen aufgebaut sind.

**Typische Denkfehler**

- Bronze «aufräumen», damit der Ladelauf durchläuft. Dann fehlt der Beleg.
- Fachliche Regeln wie den Ladeschnitt schon beim Laden anwenden. Die
  verworfenen Daten sind dann für immer weg.
- Bereinigung dort machen, wo der Fehler auffällt, meist im Bericht.

</details>
