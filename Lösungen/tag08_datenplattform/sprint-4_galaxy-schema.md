# Sprint 4: Galaxy Schema

Aufgabe: [tag08_datenplattform/sprint-4_galaxy-schema.md](../../tag08_datenplattform/sprint-4_galaxy-schema.md)

## Aufgabe 6.1: Umsatz je Ansicht

Tipps und Lösung zu den Lücken: [sql/50_analyse/umsatz_je_ansicht.md](sql/50_analyse/umsatz_je_ansicht.md). Hier geht es um die Fragen 2 und 3.

<details>
<summary><strong>Tipp 1</strong></summary>

Sortieren Sie das Ergebnis für Frage 2 nach `revenue_per_view`. Für Frage 3 genügt ein Filter auf die Zeilen, in denen `revenue` leer ist.

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

Der Event Stream kennt zwei Artikel, die im PIM fehlen. Welche Kategorie hat ihnen Team B in Sprint 3 als Inferred Member gegeben?

</details>

<details>
<summary><strong>Lösung</strong></summary>

Am höchsten ist der Umsatz je Ansicht im Dezember in der Kategorie Outerwear & Coats: 47.99 CHF. Über das ganze Jahr sind es 16.58 CHF (4'299'423.38 CHF Umsatz, 259'269 Ansichten).

### Ansichten ohne Umsatz (Frage 3)

Zwölf Zeilen haben Ansichten, aber keinen Umsatz: die Kategorie «unbekannt» in jedem Monat, zusammen 640 Ansichten. Sie gehören zu den beiden Inferred Members A99001 und A99002, die der Event Stream kennt, das PIM aber nicht. Bestellt wurden sie nie. Zeilen mit Umsatz ohne Ansichten gibt es keine.

Die Kategorie «ohne Kategorie» ist etwas anderes. Sie steht für die 60 Artikel, die im PIM keine Kategorie haben, und ihre zwölf Zeilen haben beides, 8'376.48 CHF Umsatz und 504 Ansichten.

</details>

## Aufgabe 6.2: Zwei Queries, zwei Summen

<details>
<summary><strong>Tipp 1</strong></summary>

Nehmen Sie eine Zelle: Dezember, Outerwear & Coats, mit 512 Bestellzeilen und 1'018 Ansichtszeilen. Wie viele Zeilen entstehen beim Join, und wie oft steht jede Bestellzeile darin?

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

Rechnen Sie für diese Zelle beide Summen aus: Der Umsatz steht einmal je Ansichtszeile da, die Ansichten einmal je Bestellzeile. Welcher Faktor bleibt im Quotienten übrig?

</details>

<details>
<summary><strong>Lösung</strong></summary>

Der Join verbindet in jeder Zelle jede Bestellzeile mit jeder Ansichtszeile.

### Herkunft des Unterschieds (Frage 1)

Jeder Umsatz zählt so oft, wie die Zelle Ansichtszeilen hat. Über alle Zellen ist die Summe das 811-Fache des richtigen Werts.

### Der Fehler im Quotienten (Frage 2)

Im Quotienten wird auch der Nenner vervielfacht, und zwar mit der Zahl der Bestellzeilen. Übrig bleibt das Verhältnis der beiden Zeilenzahlen, im Dezember bei Outerwear & Coats 1'018 zu 512, also 95.42 statt 47.99 CHF. Ein doppelt so hoher Wert wirkt noch plausibel, ein 811-facher Umsatz nicht.

### Die passende Prüfung (Frage 3)

Die Invariante in Abschnitt 2 des Gerüsts: Die Summe `revenue` im Ergebnis muss gleich der Summe `umsatz` in `fakt_bestellung` sein. Eine Kontrolle des Quotienten allein genügt nicht.

</details>

## Aufgabe 6.3: Darf das Ergebnis weitergegeben werden?

<details>
<summary><strong>Tipp 1</strong></summary>

Für das Maximumprinzip zählt, aus welchen Objekten das Ergebnis entsteht, auch wenn deren Kundennummern darin nicht mehr vorkommen. Eine tiefere Einstufung braucht eine benannte Regel, und jede Zelle muss sie erfüllen.

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

Die Einstufung der beiden Fact Tables steht in ihren Kommentaren. Abschnitt 4 des Gerüsts listet die Zellen mit weniger als fünf Kunden auf.

</details>

<details>
<summary><strong>Lösung</strong></summary>

In der jetzigen Form darf das Ergebnis nicht an die Agentur. Es ist vertraulich, und vier Zellen beruhen auf weniger als fünf Kunden.

### Einstufung (Frage 1)

`fakt_bestellung` und `fakt_ansicht` sind beide vertraulich, nach dem Maximumprinzip also auch das Ergebnis. Dass keine Kundennummer darin steht, ändert daran allein nichts.

### Zellen unter fünf Kunden (Frage 2)

Es sind vier, alle in der Kategorie Clothing Sets: März mit 1 Kunde, Januar und Mai mit je 3, April mit 4. Hinter dem Umsatz im März steht eine einzelne Person. Vor der Weitergabe werden diese Zellen unterdrückt oder zusammengelegt. Clothing Sets je Quartal genügt schon: 11 Kunden im ersten, 14 im zweiten Quartal. Auf der Seite der Ansichten hat die kleinste Zelle 9 Besucher und erfüllt die Regel.

### Eine tiefere Einstufung (Frage 3)

Die Einstufung darf sinken, wenn jede Zelle mindestens fünf Kunden umfasst. Das Ergebnis ist dann intern, denn es enthält keine Personendaten mehr, aber Umsatzzahlen des Unternehmens. Für die externe Agentur braucht es zusätzlich die Freigabe der Owner, Team A und Team B, und eine Vereinbarung mit der Agentur.

### Antwort an die Leitung

«In der jetzigen Form nicht. Das Ergebnis enthält zwar keine Kundennummern, aber vier Zellen der Kategorie Clothing Sets beruhen auf weniger als fünf Kunden, eine davon auf einer einzigen Person. Wir fassen diese Zellen zusammen; danach ist das Ergebnis intern eingestuft. Für den Versand an die Agentur braucht es zusätzlich die Freigabe von Team A und Team B als Owner und eine Vereinbarung mit der Agentur.»

### Kopfkommentar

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
<summary><strong>Tipp 1</strong></summary>

Das Diagramm zeigt den Umsatz je Ansicht. Welche Spalte des Ergebnisses trägt diesen Wert, in Grossbuchstaben?

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

Die Spaltennamen stehen in der Query aus 6.1 hinter `AS`. Zu Frage 2: Vergleichen Sie, wie viele Zeilen die beiden Fact Tables zusammen haben und wie viele das Ergebnis.

</details>

<details>
<summary><strong>Lösung</strong></summary>

Die Lücke lautet `values="REVENUE_PER_VIEW"`.

Die fünf umsatzstärksten Kategorien sind Outerwear & Coats (524'416.14 CHF), Jeans (497'493.46), Sweaters (335'046.78), Suits & Sport Coats (263'015.83) und Fashion Hoodies & Sweatshirts (254'933.14). Das Diagramm zeigt fünf Linien über zwölf Monate.

### SQL für die Zahlen, Python für das Bild (Frage 2)

Die Verdichtung läuft dort, wo die Daten liegen. Nach Python gelangen nur 336 Zeilen statt der 255'975 Zeilen beider Fact Tables. Zudem gelten die Invarianten und die Einstufung für genau diese Query; Werte, die in Python nachgerechnet werden, müssten erneut geprüft werden.

</details>
