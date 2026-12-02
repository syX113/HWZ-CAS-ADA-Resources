# Zonenplan prüfen

Aufgabe: [tag03_computing_cloud/uebung-4_zonenplan-pruefen.md](../../tag03_computing_cloud/uebung-4_zonenplan-pruefen.md)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Prüfen Sie jede Zeile mit zwei Fragen: Verändert die Behandlung eine Lieferung
in Bronze? Bereinigt sie etwas in Gold, das alle Nutzungen brauchen? Beides
verletzt eine Zonenregel. Vier Zeilen sind falsch.

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

Falsch sind die Zeilen 1, 2, 4 und 6. Für Frage 2: Wie behandelt der andere
Bericht die 12 Positionen mit Dezimalkomma?

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Ergebnis

- Die Zeilen 1, 2, 4 und 6 verletzen eine Zonenregel. Die Behandlung gehört in
  allen vier Fällen nach Silver; bei Zeile 1 behält Bronze die leere Datei.
- Die Differenz von 985.52 CHF ist der Umsatz der 12 Positionen mit
  Dezimalkomma. Der Umsatzbericht lässt sie weg, der andere Bericht wandelt sie
  um.
- (a) Silver mit Data Vault, (b) Gold dimensional, (c) Gold als One Big Table.

### Begründung

#### 1. Korrekturen

| Nr. | Urteil | richtige Zone |
|---:|---|---|
| 1 | falsch | Bronze behält die Datei, Silver kennzeichnet die Lücke |
| 2 | falsch | Silver |
| 3 | richtig | Silver |
| 4 | falsch | Silver |
| 5 | richtig | Silver |
| 6 | falsch | Silver |

- Zeile 1: Bronze behält auch die leere Datei; sie belegt, was geliefert wurde.
  Der Ladelauf muss mit 0 Byte umgehen können. In Silver: den Tag als
  Lieferlücke kennzeichnen, die 124 Positionen als verwaist markieren, die Datei
  beim Shop nachfordern.
- Zeile 2: In Silver das Dezimalkomma in eine Zahl umwandeln (typisieren). Dann
  rechnen alle Berichte mit denselben Werten. Bereinigung in Gold ist die
  häufigste Regelverletzung.
- Zeile 4: Bronze verwirft nichts. Der Ladeschnitt ist eine fachliche Regel und
  gehört nach Silver: Die 250 Events zählen nicht zu 2025, bleiben aber für 2026
  erhalten.
- Zeile 5, Hintergrund: 1'465 dieser Bestellungen stammen vom 17.11. bis 31.12.
  von Kundennummern, die in keinem Abzug stehen; der letzte Abzug ist vom 15.11.
  Die übrigen 30 tragen Nummern ausserhalb des Nummernkreises im CRM (K000001
  bis K100000).
- Zeile 6: In Silver die Kursreihe für jeden Tag fortschreiben (letzter
  verfügbarer Kurs) und so gekennzeichnet ablegen. Die 110 Tage sind 104 Tage an
  Wochenenden und 6 Bankfeiertage, an denen kein Referenzkurs erscheint. In Gold
  würde jeder Bericht eine eigene Regel wählen.

#### 2. Differenz

4'299'423.38 minus 4'298'437.86 ergibt 985.52 CHF. Das ist der Umsatz der
Positionen mit Dezimalkomma: Der Umsatzbericht lässt sie weg, der andere Bericht
wandelt sie um. Jeder Gold-Bericht bereinigt nach eigener Regel, deshalb zeigen
beide für dieselbe Frage verschiedene Zahlen. Steht die Regel einmal in Silver,
rechnen beide mit denselben Werten.

#### 3. Zuordnung

| Anforderung | Zone | Ansatz |
|---|---|---|
| (a) Nachweis gegenüber der Revision | Silver, dazu Bronze als Archiv der Lieferungen | Data Vault |
| (b) Umsatz je Kategorie und Monat | Gold | dimensional |
| (c) 200 Merkmale je Kunde | Gold | One Big Table |

- Data Vault: Jeder Satellite hält Quelle und Ladezeitpunkt fest.
- Dimensional: Fact Table der Positionen, Dimensionen Artikel mit Kategorie und
  Datum.
- One Big Table: eine Zeile je Kunde, eine Spalte je Merkmal.

3NF passt zur Integration überlappender Quellen in Silver, etwa Kunden aus Shop
und CRM. Die Zone legt fest, wo eine Verarbeitung stattfindet, der
Modellierungsansatz, wie die Tabellen aufgebaut sind.

### Typische Denkfehler

- Bronze «aufräumen», damit der Ladelauf durchläuft. Dann fehlt der Beleg.
- Fachliche Regeln wie den Ladeschnitt schon beim Laden anwenden. Die
  verworfenen Daten sind dann für immer weg.
- Bereinigung dort machen, wo der Fehler auffällt, meist im Bericht.

</details>
