# Neu rechnen oder korrigieren

Aufgabe: [tag06_data_engineering/kurzuebung-3_neu-rechnen-oder-korrigieren.ipynb](../../tag06_data_engineering/kurzuebung-3_neu-rechnen-oder-korrigieren.ipynb)

<details>
<summary><strong>Tipp 1</strong></summary>

Trennen Sie zwei Fragen. Was geschieht mit dem Datenbestand, auf dem alle späteren Auswertungen aufbauen? Und was geschieht mit den Berichten, die das Controlling schon in der Hand hat? Die erste Frage entscheidet das Datenteam allein, die zweite mit dem Controlling.

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

Vergleichen Sie je Fehler die grösste Abweichung eines Monats mit dem, was das Controlling als wesentlich ansieht. Der Betrag allein sagt wenig.

Welche Tage Fehler 1 betrifft, steht im Raw Layer; die Preise mit Komma lassen sich dort finden. Prüfen Sie mit `compare`, was nach Ihrem Backfill noch falsch ist.

</details>

<details>
<summary><strong>Lösung</strong></summary>

Lösungs-Notebook: [kurzuebung-3_neu-rechnen-oder-korrigieren_loesung.ipynb](kurzuebung-3_neu-rechnen-oder-korrigieren_loesung.ipynb)

Im Datenbestand werden beide Fehler behoben, neu ausgeliefert wird nur der Dezemberbericht.

| Fehler | Datenbestand | Berichte | anders, wenn … |
|---|---|---|---|
| 1 | (a), vertretbar (b) | (y) | die Abweichung eines Monats die Wesentlichkeitsgrenze überschreitet oder eine Entscheidung auf der Zahl beruht |
| 2 | (b) für den Dezember, vertretbar (a) | (x) für den Dezember | der Fehler vor dem Versand des Dezemberberichts aufgefallen wäre |

### Wie gross die Fehler sind (Abschnitt 1)

| Grösse | Fehler 1 | Fehler 2 |
|---|---:|---:|
| Abweichung im Jahr, CHF | -985.52 | +100'243.56 |
| betroffene Monate | 7 | 1 |
| grösste Abweichung eines Monats | -0.11 % im Mai | +16.7 % im Dezember |

Zusammengezählt ergeben die Monatsberichte 4'398'681.42 CHF statt 4'299'423.38 CHF, 2.3 % zu viel. Auf das Jahr verteilt wirkt Fehler 2 klein. Massgebend ist der Monat, auf den sich der Bericht bezieht.

### Was der korrigierte Code bewirkt (Abschnitt 2)

| Stand des Marts | falsche Tage | Jahresumsatz |
|---|---:|---:|
| Code korrigiert, nichts neu gerechnet | 38 | 4'398'681.42 |
| nur Dezember neu gerechnet | 7 | 4'298'656.50 |
| Dezember und die Tage mit Komma im Preis | 0 | 4'299'423.38 |
| ganzes Jahr neu gerechnet | 0 | 4'299'423.38 |

Beide Sätze aus dem Datenteam sind falsch. Der korrigierte Code schreibt nur neue Tage richtig, die 38 falschen bleiben, bis sie neu gerechnet werden. Und wer nur den Dezember neu rechnet, behält sieben falsche Tage zwischen April und November, denn Fehler 1 wirkt auch dort.

### Der Datenbestand (Abschnitt 3)

Das ganze Jahr neu zu rechnen (a) behebt beide Fehler in einem Lauf. Man muss dafür nicht wissen, welche Tage betroffen sind, und hier dauert es Sekunden.

Der gezielte Backfill (b) umfasst den Dezember und die Tage mit Komma im Preis, zusammen neun Zeiträume, und führt zum selben Ergebnis. Er lohnt sich, wenn das Neurechnen teuer ist. Ein Tag, der in der Liste fehlt, bleibt allerdings falsch, ohne dass es jemand merkt.

Nicht neu zu rechnen (c) ist für keinen der beiden Fehler vertretbar, auch wenn Fehler 1 klein ist. Jede spätere Auswertung übernimmt den falschen Stand. Der Jahresbericht im Februar läge mit Fehler 1 um 985.52 CHF zu tief, mit Fehler 2 um 100'243.56 CHF zu hoch und mit beiden zusammen um 99'258.04 CHF zu hoch.

### Die Berichte (Abschnitt 3)

Der Dezemberbericht geht berichtigt neu hinaus (x). Der Korrekturvermerk gehört dazu, sonst liegen beim Controlling zwei Fassungen, und niemand weiss, welche gilt. Den Bericht ohne Hinweis stehen zu lassen (z), ist bei 16.7 % Abweichung nicht vertretbar.

Die sechs Berichte von April bis November mit Fehler 1 bleiben, und der Jahresbericht weist die Korrektur in einer Überleitung aus (y). Sie neu auszuliefern ist vertretbar, wenn das Controlling jede Abweichung berichtigt sehen will. Bei höchstens 0.11 % bringt das vor allem Rückfragen.

Die Entscheidung wechselt in diesen Fällen:

- Die Abweichung eines Monats überschreitet die Wesentlichkeitsgrenze des Controllings, oder eine Entscheidung beruht auf der Monatszahl. Dann geht auch dieser Bericht neu hinaus.
- Fehler 2 wäre vor dem Versand aufgefallen. Dann genügt die Korrektur vor der Veröffentlichung.
- Das Neurechnen eines Jahres dauert Stunden, und die betroffenen Tage sind sicher bekannt. Dann ist der gezielte Backfill die bessere Wahl.
- Das Datenteam muss später erklären können, was am 5. Januar im Bericht stand. Dann bleibt der alte Stand mit seiner Transaction Time erhalten.

### Drei Sätze für das Controlling (Abschnitt 4)

> Der Dezemberumsatz war um 100'243.56 CHF zu hoch, weil stornierte Bestellungen nach einer Änderung im Shopsystem mitgezählt wurden; Sie erhalten den Dezemberbericht berichtigt und mit Vermerk neu. In sieben Monaten fehlten ausserdem zusammen 985.52 CHF, höchstens 0.11 % eines Monats; die Berichte von April bis November bleiben, der Jahresbericht weist die Korrektur in einer Überleitung aus. Beide Ursachen sind behoben, und neue Prüfungen halten eine solche Lieferung künftig an, bevor ein Bericht entsteht.

Die Sätze nennen Betrag, Ursache und was sich für das Controlling ändert.

### Fürs Plenum (8 Minuten)

Zuerst je Fehler Handzeichen für (a), (b) oder (c) und für (x), (y) oder (z), danach lesen zwei Teams ihre drei Sätze vor.

1. Wer hat Fehler 1 anders entschieden als Fehler 2, und mit welchem Kriterium?
2. Ab welcher Abweichung eines Monats würden Sie einen Bericht neu ausliefern, und wer legt diese Grenze fest?
3. Was müsste die Pipeline prüfen, damit sie eine solche Lieferung anhält, bevor ein Bericht entsteht?

</details>
