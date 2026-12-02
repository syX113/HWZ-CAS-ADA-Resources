# Sprint 4: Galaxy Schema

Aufgabe: [tag08_datenplattform/sprint-4_galaxy-schema.md](../../tag08_datenplattform/sprint-4_galaxy-schema.md)

## Aufgabe 6.1: Umsatz je Ansicht

Tipps und Lösung zu den Lücken:
[sql/50_analyse/umsatz_je_ansicht.md](sql/50_analyse/umsatz_je_ansicht.md).

<details>
<summary><strong>Lösung</strong> zu den beiden Fragen</summary>

### Ergebnis

Am höchsten ist der Umsatz je Ansicht im Dezember in der Kategorie Outerwear &
Coats: 47.99 CHF je Ansicht. Über das ganze Jahr sind es 16.58 CHF
(4'299'423.38 CHF Umsatz, 259'269 Ansichten).

Zwölf Zeilen haben Ansichten, aber keinen Umsatz: die Kategorie «unbekannt»
in jedem Monat, zusammen 640 Ansichten. Das sind die Ansichten der beiden
Inferred Members A99001 und A99002, die der Event Stream kennt, das PIM aber nicht.
Bestellt wurden sie nie. Zeilen mit Umsatz ohne Ansichten gibt es keine.

Nicht zu verwechseln: «ohne Kategorie» steht für die 60 Artikel, die im PIM
keine Kategorie haben. Diese zwölf Zeilen haben beides, 8'376.48 CHF Umsatz und
504 Ansichten.

</details>

## Aufgabe 6.2: Zwei Queries, zwei Summen

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Nehmen Sie eine Zelle: Dezember, Outerwear & Coats, mit 512 Bestellzeilen und
1'018 Ansichtszeilen. Wie viele Zeilen entstehen beim Join, und wie oft steht
jede Bestellzeile darin?

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Ergebnis

Der Join verbindet in jeder Zelle jede Bestellzeile mit jeder Ansichtszeile.
Jeder Umsatz zählt so oft, wie die Zelle Ansichtszeilen hat; über alle Zellen
ist die Summe das 811-Fache des richtigen Werts. Im Quotienten wird auch der
Nenner vervielfacht, und zwar mit der Zahl der Bestellzeilen. Der Fehler im
Quotienten ist deshalb nur das Verhältnis der beiden Zeilenzahlen: im
Dezember bei Outerwear & Coats 1'018 zu 512, also 95.42 statt 47.99 CHF. Ein
doppelt so hoher Wert wirkt plausibel; ein 811-facher Umsatz nicht.

Gefunden hätte den Fehler die Invariante in Abschnitt 2 des Gerüsts: Die
Summe `revenue` im Ergebnis muss gleich der Summe `umsatz` in
`fakt_bestellung` sein.

### Typische Denkfehler

- Viele prüfen nur den Quotienten, weil er die gefragte Zahl ist. Eine
  Verhältniszahl verdeckt aber einen Fan-out, erst die Summen zeigen ihn.

</details>

## Aufgabe 6.3: Darf das Ergebnis weitergegeben werden?

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Das Maximumprinzip fragt nicht, welche Spalten im Ergebnis stehen, sondern
aus welchen Objekten es entsteht. Die Senkung braucht eine benannte Regel, und
die Regel muss für jede Zelle erfüllt sein.

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Ergebnis

Nach dem Maximumprinzip ist das Ergebnis **vertraulich**: `fakt_bestellung`
und `fakt_ansicht` sind beide vertraulich. Dass keine Kundennummer im
Ergebnis steht, ändert daran allein nichts.

Vier Zellen liegen unter fünf Kunden, alle in der Kategorie Clothing Sets:
März mit 1 Kunde, Januar und Mai mit je 3, April mit 4. Hinter dem Umsatz im
März steht eine einzelne Person. Diese Zellen werden vor der Weitergabe
unterdrückt oder zusammengelegt, etwa Clothing Sets für das ganze Quartal oder
in eine Sammelkategorie. Auf der Seite der Ansichten hat die kleinste Zelle
9 Besucher und erfüllt die Regel.

Sinken darf die Einstufung erst, wenn jede Zelle mindestens fünf Kunden
umfasst. Dann ist das Ergebnis **intern**: Es enthält keine Personendaten
mehr, aber Umsatzzahlen des Unternehmens. Für die externe Agentur braucht es
zusätzlich die Freigabe der Owner, Team A und Team B, und eine Vereinbarung mit
der Agentur.

Eine mögliche Antwort an die Leitung: «In der jetzigen Form nicht. Das
Ergebnis enthält zwar keine Kundennummern, aber vier Zellen der Kategorie
Clothing Sets beruhen auf weniger als fünf Kunden, eine davon auf einer
einzigen Person. Wir fassen diese Zellen zusammen; danach ist das Ergebnis
intern eingestuft. Für den Versand an die Agentur braucht es zusätzlich die
Freigabe von Team A und Team B als Owner und eine Vereinbarung mit der
Agentur.»

Kopfkommentar der Auswertung:

```text
owner:            Team A und Team B (je Beitrag)
classification:   vertraulich; nach Zusammenlegen der vier Zellen unter fünf
                  Kunden intern (Regel: mindestens fünf Kunden je Zelle)
source_lineage:   mart.fakt_bestellung, mart.fakt_ansicht, mart.dim_datum,
                  mart.dim_artikel; mart.dim_kunde für die Zellprüfung
contract_version: gegen fakt_bestellung 1.0, fakt_ansicht 1.0, dim_artikel 1.1,
                  dim_datum 1.0
freshness_slo:    verfügbar bis 07.00 des Folgetags (späteste der Beiträge)
```

</details>

## Aufgabe 6.4: Zusatz, Auswertung mit Python

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Das Diagramm zeigt den Umsatz je Ansicht. Welche Spalte des Ergebnisses
trägt diesen Wert, in Grossbuchstaben?

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Ergebnis

Lücke: `values="REVENUE_PER_VIEW"`.

Die fünf umsatzstärksten Kategorien sind Outerwear & Coats (524'416.14 CHF),
Jeans (497'493.46), Sweaters (335'046.78), Suits & Sport Coats (263'015.83) und
Fashion Hoodies & Sweatshirts (254'933.14). Das Diagramm zeigt fünf Linien
über zwölf Monate.

SQL rechnet, und Python zeichnet nur. Die Verdichtung läuft dort, wo die
Daten liegen, und nach Python gelangen nur 336 Zeilen statt 255'975
Fact-Zeilen. Die Invarianten und die Einstufung gelten für genau diese Query;
Werte, die in Python nachgerechnet werden, müssten erneut geprüft werden.

</details>
