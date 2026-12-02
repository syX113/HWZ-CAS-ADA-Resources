# Neu rechnen oder korrigieren

Aufgabe: [tag06_data_engineering/kurzuebung-3_neu-rechnen-oder-korrigieren.ipynb](../../tag06_data_engineering/kurzuebung-3_neu-rechnen-oder-korrigieren.ipynb)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Trennen Sie zwei Fragen. Was geschieht mit dem Datenbestand, auf dem alle späteren
Auswertungen aufbauen? Und was geschieht mit den Berichten, die das Controlling schon in
der Hand hat? Die erste Frage entscheidet das Datenteam, die zweite entscheidet es mit
dem Controlling.

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

Vergleichen Sie je Fehler die grösste Abweichung eines Monats mit dem, was das
Controlling als wesentlich ansieht, nicht den Betrag allein. Welche Tage Fehler 1
betrifft, steht im Raw Layer: Die Preise mit Komma lassen sich dort finden. Prüfen Sie
mit `compare`, was nach Ihrem Backfill noch falsch ist.

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Ergebnis

| Grösse | Fehler 1 | Fehler 2 |
|---|---:|---:|
| Abweichung im Jahr, CHF | -985.52 | +100'243.56 |
| betroffene Monate | 7 | 1 |
| grösste Abweichung eines Monats | -0.11 % im Mai | +16.7 % im Dezember |

Zusammengezählt ergeben die Monatsberichte 4'398'681.42 CHF statt 4'299'423.38 CHF,
2.3 % zu viel. Abschnitt 2 zeigt, was der korrigierte Code allein
bewirkt und was ein Backfill:

| Stand des Marts | falsche Tage | Jahresumsatz |
|---|---:|---:|
| Code korrigiert, nichts neu gerechnet | 38 | 4'398'681.42 |
| nur Dezember neu gerechnet | 7 | 4'298'656.50 |
| ganzes Jahr neu gerechnet | 0 | 4'299'423.38 |
| Dezember und die Tage mit Komma im Preis | 0 | 4'299'423.38 |

Die Entscheidung der Musterlösung:

| Fehler | Datenbestand | Berichte | anders, wenn … |
|---|---|---|---|
| 1 | (a), vertretbar (b) | (y) | eine Monatsabweichung die Wesentlichkeitsgrenze überschreitet oder eine Entscheidung auf der Zahl beruht |
| 2 | (b) Dezember, vertretbar (a) | (x) Dezember | der Fehler vor dem Versand des Dezemberberichts aufgefallen wäre |

Drei Sätze für das Controlling, als Beispiel:

> Der Dezemberumsatz war um 100'243.56 CHF zu hoch, weil stornierte Bestellungen nach
> einer Änderung im Shopsystem mitgezählt wurden; Sie erhalten den Dezemberbericht
> berichtigt und mit Vermerk neu. Zusätzlich fehlten über sieben Monate verteilt
> 985.52 CHF, höchstens 0.11 % eines Monats; die Berichte von April bis November
> bleiben, der Jahresbericht weist diese Korrektur in einer Überleitung aus. Beide
> Ursachen sind behoben, und neue Prüfungen halten eine solche Lieferung künftig an,
> bevor ein Bericht entsteht.

### Mögliche Lösungen

#### Variante A: ganzes Jahr neu rechnen

Der Backfill über das ganze Jahr behebt beide Fehler in einem Lauf und braucht kein
Wissen darüber, welche Tage betroffen sind. Im Datenbestand 2025 dauert er Sekunden. Der
Dezemberbericht geht berichtigt und mit Vermerk neu hinaus, die Monate April bis
November bleiben, der Jahresbericht leitet die 985.52 CHF über.

#### Variante B: gezielter Backfill

Neu gerechnet werden der Dezember und die Tage mit Komma im Preis, die der Raw Layer
nennt, im Datenbestand neun Zeiträume. Das Ergebnis ist dasselbe wie in Variante A. Der
gezielte Backfill lohnt sich, wenn das Neurechnen teuer ist, und setzt voraus, dass die
betroffenen Tage vollständig bekannt sind. Ein Tag, den die Liste übersieht, bleibt
falsch, ohne dass es jemand merkt.

#### Variante C: alle betroffenen Monatsberichte neu ausliefern

Auch die sechs betroffenen Berichte von April bis November gehen neu hinaus. Das ist
vertretbar, wenn das Controlling jede Abweichung im Bericht korrigiert sehen will. Sechs Korrekturen unter
0.11 % erzeugen allerdings mehr Rückfragen als Nutzen.

#### Nicht vertretbar

- (c) für einen der beiden Fehler: Der Mart bleibt falsch, und jede spätere Auswertung
  erbt den Fehler. Der Jahresbericht im Februar läge mit (c) für Fehler 1 um 985.52 CHF
  zu tief, für Fehler 2 um 100'243.56 CHF zu hoch, für beide um 99'258.04 CHF zu hoch.
- (z) für Fehler 2: Ein Bericht, der 16.7 % zu hoch liegt, bleibt nicht ohne Hinweis
  stehen.

#### Wann die Entscheidung anders ausfällt

- Überschreitet die Abweichung eines Monats die Wesentlichkeitsgrenze des Controllings
  oder beruht eine Entscheidung auf der Monatszahl, geht auch dieser Bericht neu hinaus.
- Wäre Fehler 2 vor dem Versand des Dezemberberichts aufgefallen, genügte die Korrektur
  vor der Veröffentlichung.
- Dauert das Neurechnen eines Jahres Stunden, lohnt sich Variante B, sofern die
  betroffenen Tage sicher bekannt sind.
- Muss das Datenteam später erklären, was am 5. Januar im Bericht stand, hält es den
  alten Stand mit seiner Transaction Time fest, statt ihn zu überschreiben.

### Kriterien einer guten Antwort

- Sie entscheidet je Fehler getrennt über Datenbestand und Berichte.
- Sie misst den Fehler am Monat, auf den sich ein Bericht bezieht, nicht am Betrag
  allein.
- Sie zeigt, dass der korrigierte Code allein den Datenbestand nicht repariert.
- Sie nennt eine überprüfbare Bedingung für eine andere Entscheidung, etwa eine
  Wesentlichkeitsgrenze in Prozent.
- Die drei Sätze nennen Betrag, Ursache und Folge für das Controlling, ohne Begriffe aus
  der Programmierung.

### Typische Denkfehler

- «Seit der Code korrigiert ist, stimmen die Zahlen wieder.» Der korrigierte Code
  schreibt nur neue Tage richtig; die 38 falschen Tage bleiben, bis sie neu gerechnet
  werden.
- «Es genügt, den Monat mit dem grossen Fehler neu zu rechnen.» Fehler 1 wirkt in
  sieben Monaten; nach einem Backfill nur des Dezembers bleiben sieben Tage falsch.
- «Die Abweichung ist klein, also tun wir nichts.» Die Grösse entscheidet über den
  Bericht, nicht über den Datenbestand; der muss stimmen, weil spätere Auswertungen auf
  ihm aufbauen.
- «Im Jahr macht Fehler 2 nur 2.3 % aus.» Auf das Jahr verteilt verdünnt sich der
  Fehler; im Dezember beträgt er 16.7 %.
- «Der berichtigte Bericht ersetzt den alten stillschweigend.» Ohne Korrekturvermerk
  passen die Zahlen in den Unterlagen des Controllings nicht mehr zusammen.

### Leitfragen für die Besprechung

Im Plenum zuerst je Fehler Handzeichen für (a), (b) oder (c) und für (x), (y) oder (z),
danach lesen zwei Teams ihre drei Sätze vor.

1. Warum genügt der korrigierte Code nicht, und welche Zelle hat das gezeigt?
2. Wer hat Fehler 1 anders entschieden als Fehler 2, und mit welchem Kriterium?
3. Ab welcher Abweichung eines Monats würden Sie einen Bericht neu ausliefern, und wer
   legt diese Grenze fest?
4. Was müsste die Pipeline prüfen, damit sie eine solche Lieferung anhält, bevor ein
   Bericht entsteht?

Vollständiger Lösungsweg mit Ausgaben:
[kurzuebung-3_neu-rechnen-oder-korrigieren_loesung.ipynb](kurzuebung-3_neu-rechnen-oder-korrigieren_loesung.ipynb)

</details>
