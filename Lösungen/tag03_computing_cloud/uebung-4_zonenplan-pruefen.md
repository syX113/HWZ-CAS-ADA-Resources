# Zonenplan prüfen

Aufgabe: [tag03_computing_cloud/uebung-4_zonenplan-pruefen.md](../../tag03_computing_cloud/uebung-4_zonenplan-pruefen.md)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Prüfen Sie jede Zeile mit drei Fragen: Verändert die Behandlung eine Lieferung
in Bronze? Bereinigt sie in Gold etwas, das alle Nutzungen brauchen? Verdichtet
sie in Silver? Lautet eine Antwort Ja, ist eine Zonenregel verletzt.

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

Drei Zeilen sind falsch: 1, 2 und 4. Für Frage 2: Wie behandelt der andere
Bericht die 12 Positionen mit Dezimalkomma?

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Ergebnis

- Die Zeilen 1, 2 und 4 verletzen eine Zonenregel. Die Behandlung gehört in
  allen drei Fällen nach Silver; bei Zeile 1 und 4 behält Bronze die Lieferung
  unverändert. Die Zeilen 3, 5 und 6 sind richtig geplant.
- Die Differenz von 985.52 CHF ist der Umsatz der 12 Positionen mit
  Dezimalkomma. Der Umsatzbericht lässt sie weg, der andere Bericht wandelt sie
  um.
- (a) Gold als One Big Table, (b) Silver mit Data Vault, (c) Gold dimensional.

### Begründung

#### 1. Prüfung des Plans

| Nr. | Urteil | richtige Zone |
|---:|---|---|
| 1 | falsch | Bronze behält die Datei, Silver kennzeichnet die Lücke |
| 2 | falsch | Silver |
| 3 | richtig | Silver |
| 4 | falsch | Bronze behält die Events, Silver wendet den Ladeschnitt an |
| 5 | richtig | Silver |
| 6 | richtig | Gold |

- Zeile 1: Bronze behält auch die leere Datei; sie belegt, was geliefert wurde.
  Der Ladelauf muss mit 0 Byte umgehen können. In Silver wird der Tag als
  Lieferlücke gekennzeichnet, die 124 Positionen werden als verwaist markiert,
  und das Datenteam fordert die Datei beim Shop nach.
- Zeile 2: In Silver wird das Dezimalkomma in eine Zahl umgewandelt (typisiert).
  Dann rechnen alle Berichte mit denselben Werten. Eine Bereinigung in Gold ist
  die häufigste Verletzung der Zonenregeln.
- Zeile 3: Dubletten zu entfernen ist Bereinigung, die alle Nutzungen brauchen,
  also Silver.
- Zeile 4: Bronze verwirft nichts. Der Ladeschnitt ist eine fachliche Regel und
  gehört nach Silver. Die 250 Events zählen nicht zu 2025, bleiben aber für 2026
  erhalten.
- Zeile 5: Der Platzhalter ist eine Regel für alle Nutzungen, also Silver. Zum
  Hintergrund: 1'465 dieser Bestellungen stammen vom 17.11. bis 31.12. von
  Kundennummern, die in keinem Abzug stehen, weil der letzte Abzug vom 15.11.
  ist. Die übrigen 30 haben Nummern ausserhalb des Nummernkreises des CRM
  (K000001 bis K100000).
- Zeile 6: Der Bestand am Monatsende ist eine Verdichtung für einen bestimmten
  Bericht. Sie gehört nach Gold und baut auf dem bereinigten Tagesbestand in
  Silver auf.

#### 2. Differenz

4'299'423.38 minus 4'298'437.86 ergibt 985.52 CHF. Das ist der Umsatz der
Positionen mit Dezimalkomma: Der Umsatzbericht lässt sie weg, der andere Bericht
wandelt sie um. Jeder Gold-Bericht bereinigt nach eigener Regel, deshalb zeigen
beide für dieselbe Frage verschiedene Zahlen. Steht die Regel einmal in Silver,
rechnen beide mit denselben Werten.

#### 3. Zone und Modellierungsansatz

| Anforderung | Zone | Ansatz |
|---|---|---|
| (a) 200 Merkmale je Kunde | Gold | One Big Table |
| (b) Nachweis gegenüber der Revision | Silver, dazu Bronze als Archiv der Lieferungen | Data Vault |
| (c) Umsatz je Kategorie und Monat | Gold | dimensional |

- One Big Table: eine Zeile je Kunde, eine Spalte je Merkmal, so wie das
  Prognosemodell sie liest.
- Data Vault: Jeder Satellite hält Quelle und Ladezeitpunkt fest.
- Dimensional: eine Fact Table der Positionen mit den Dimensionen Artikel, samt
  Kategorie, und Datum.

3NF passt zur Integration überlappender Quellen in Silver, etwa der Kunden aus
Shop und CRM. Die Zone legt fest, wo eine Verarbeitung stattfindet, der
Modellierungsansatz, wie die Tabellen aufgebaut sind.

### Typische Denkfehler

- Bronze «aufräumen», damit der Ladelauf durchläuft. Dann fehlt der Beleg.
- Fachliche Regeln wie den Ladeschnitt schon beim Laden anwenden. Die
  verworfenen Daten sind dann für immer weg.
- Bereinigen, wo der Fehler auffällt, meist im Bericht.
- Jede Verdichtung für verdächtig halten. In Gold ist sie die Regel.

</details>
