# Sprint 2b: Dimensionen

Aufgabe: [tag08_datenplattform/sprint-2b_dimensionen.md](../../tag08_datenplattform/sprint-2b_dimensionen.md)

## Aufgabe 4.1: Dimension laden

Tipps und Lösung stehen je Team in einer eigenen Datei:

| Team | Tipps und Lösung | Lösungs-SQL |
|---|---|---|
| A | [sql/30_mart/team-a_dim_kunde.md](sql/30_mart/team-a_dim_kunde.md) | [team-a_dim_kunde_loesung.sql](sql/30_mart/team-a_dim_kunde_loesung.sql) |
| B | [sql/30_mart/team-b_dim_artikel.md](sql/30_mart/team-b_dim_artikel.md) | [team-b_dim_artikel_loesung.sql](sql/30_mart/team-b_dim_artikel_loesung.sql) |
| C | [sql/30_mart/team-c_dim_lager.md](sql/30_mart/team-c_dim_lager.md) | [team-c_dim_lager_loesung.sql](sql/30_mart/team-c_dim_lager_loesung.sql) |
| D | [sql/30_mart/team-d_dim_grund.md](sql/30_mart/team-d_dim_grund.md) | [team-d_dim_grund_loesung.sql](sql/30_mart/team-d_dim_grund_loesung.sql) |

## Aufgabe 4.2: Type 2 auch auf dem Ort?

<details>
<summary><strong>Tipp 1</strong></summary>

Der Ort fehlt in einzelnen Abzügen. Wie viele Versionen legt die Regel «neue Version, wenn sich `ort` unterscheidet» bei einem Kunden mit den Abzügen Bern, leer, Bern an? Und bei leer, Bern, Bern?

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

Die Query aus den Unterlagen vergleicht mit `<>`. Was ergibt ein solcher Vergleich, wenn eine Seite `NULL` ist, und zählt er dieselben Fälle wie die Regel aus Tipp 1?

</details>

<details>
<summary><strong>Lösung</strong></summary>

Team A lehnt den Vorschlag ab. `ort` bleibt Type 1 mit dem letzten bekannten Wert (`LAST_VALUE(ort) IGNORE NULLS`).

### Schätzung und Query (Fragen 1 bis 3)

Mit Type 2 auch auf `ort` entstehen 116'917 statt 116'682 Versionen (ohne Platzhalter), also 235 zusätzliche. Die Query findet dagegen keinen einzigen Wechsel zwischen zwei bekannten Orten.

Alle 235 Versionen stammen aus Lücken: 120 Mal fehlt der Ort im früheren Abzug, 115 Mal im späteren. Die Query zählt sie nicht, weil ein Vergleich mit `NULL` über `<>` nie wahr ist. Die Regel für eine neue Version vergleicht mit `IS DISTINCT FROM` und behandelt jede Lücke als Änderung.

### Entscheid (Frage 4)

Type 2 brächte 235 Versionen ohne fachliche Bedeutung. Bei einem Kunden mit Bern, leer, Bern sähe es für das CRM-Team so aus, als wäre er zweimal umgezogen.

Liefert das CRM später echte Wechsel und wird die Frage nach Umzügen wichtig, ändert sich der Data Contract. `ort` als Type 2 ist ein Breaking Change, Version 2.0, weil sich der SCD-Typ ändert (`change_policy` in `vertraege/dim_kunde.yml`).

### Vergleich mit Tag 6

Tag 6 zählt mit Type 2 auf Ort und Segment 116'922 Versionen, fünf mehr. Der Unterschied liegt am Text 'nan': Tag 6 liest ihn als Wert, Tag 8 macht wie Tag 7 daraus `NULL`, weil 'nan' kein Ortsname ist. Fünf Kunden wechseln bei gleichem Segment zwischen leerem Ort und 'nan'; für Tag 8 ist das keine Änderung.

</details>

## Aufgabe 4.3: Neu aufbauen oder nachführen

<details>
<summary><strong>Tipp 1</strong></summary>

Spielen Sie Fassung 2 für einen Artikel durch, der heute die Nummer 20'000 trägt. Welche Nummer trägt er morgen, wenn vor ihm ein neuer Artikel einsortiert wird? Worauf zeigt dann die Zeile in `fakt_ansicht`, die gestern mit 20'000 geladen wurde?

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

In Fassung 1 landet der neue Artikel im Zweig `WHEN NOT MATCHED`. Welche Werte ändern sich dabei an den bestehenden Sätzen? Zu Frage 2: Welche Zahl im Dashboard müsste auffallen, damit am Morgen jemand nachfragt?

</details>

<details>
<summary><strong>Lösung</strong></summary>

Team B übernimmt Fassung 1. `fakt_ansicht` wird an Tag 8 nachgeführt, und ein Surrogate Key, auf den geladene Zeilen zeigen, darf sich nicht mehr ändern.

### Wirkung auf die Fact Table (Frage 1)

Fassung 1 lässt bestehende Sätze unverändert. Der neue Artikel erhält den nächsten Wert der Sequenz, alle anderen behalten ihren Key. Die gestern geladenen Zeilen zeigen weiterhin auf den richtigen Satz.

Fassung 2 vergibt bei jedem Lauf alle Keys neu. Der neue Artikel schiebt jeden Artikel, der alphabetisch nach ihm kommt, um eine Nummer nach hinten. Die gestern geladenen Zeilen behalten ihre alten Nummern und zeigen danach auf den jeweils vorangehenden Satz, also auf einen anderen Artikel oder eine andere Preisversion.

### Das Dashboard am Morgen (Frage 2)

Kaum. Es erscheint keine Fehlermeldung, und die Summe der Ansichten bleibt zunächst gleich; nur Kategorie und Preis der verschobenen Ansichten stimmen nicht mehr. Der nächste `MERGE` auf dem Grain findet die alten Kombinationen nicht mehr und fügt dieselben Ansichten mit neuen Nummern ein zweites Mal ein. Erst dann steigen die Ansichten im Dashboard.

### Der Neuaufbau an Tag 7 (Frage 3)

An Tag 7 baute jeder Lauf Dimension und Fact Table gemeinsam neu auf. Die Keys änderten sich, aber auf beiden Seiten zusammen.

</details>

## Aufgabe 4.4: Review 2, Assertions gegenseitig prüfen

<details>
<summary><strong>Tipp 1</strong></summary>

Stellen Sie sich zu jeder Assertion eine Bestellung vom 3. März vor, die über `bestelltag >= gueltig_ab AND bestelltag < gueltig_bis` anschliesst. Wie viele Versionen findet sie, wenn die Assertion verletzt ist?

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

Zwei Zeiträume `[a_ab, a_bis)` und `[b_ab, b_bis)` haben einen gemeinsamen Tag, wenn jeder beginnt, bevor der andere endet.

</details>

<details>
<summary><strong>Lösung</strong></summary>

Lösungs-SQL: [scd2_assertions_loesung.sql](sql/40_qualitaet/scd2_assertions_loesung.sql), Erläuterungen dazu in [scd2_assertions.md](sql/40_qualitaet/scd2_assertions.md).

Die Lücke lautet `a.gueltig_ab < b.gueltig_bis AND b.gueltig_ab < a.gueltig_bis`.

### Fehler und Folgen (Frage 2)

| Assertion | Fehler, den sie findet | Folge in der Fact Table |
|---|---|---|
| Surrogate Key eindeutig | zwei Sätze mit demselben Key, etwa nach einem doppelt eingefügten Platzhalter oder einem `ROW_NUMBER()` je Teilmenge | Eine Fact-Zeile trifft zwei Sätze; Kennzahlen zählen doppelt. |
| genau ein aktueller Satz je Business Key | alte Version nicht abgeschlossen oder keine aktuelle Version | Auswertungen «nach aktuellem Stand» zählen einen Kunden doppelt oder gar nicht. |
| keine Überschneidung | zwei Versionen gelten am selben Tag | Ein Fact dieses Tages trifft beide Versionen: Fan-out, die Summe wächst. |
| keine Lücke | zwischen zwei Versionen liegt ein Tag ohne Version | Ein Fact dieses Tages findet keine Version und landet bei `-1`, obwohl der Kunde bekannt ist. |

Die Zusatzprüfung «kein leerer Zeitraum» findet Versionen mit `gueltig_ab >= gueltig_bis`, die an keinem einzigen Tag gelten.

### Ergebnis der Prüfung (Frage 3)

Mit den Referenzlösungen zeigen alle Zeilen 0, für `dim_kunde` wie für `dim_artikel`. Die Platzhalter sind vollständig (`-1` und `-2` in `dim_kunde`, `-1` in `dim_artikel`), und jeder Key hat das vereinbarte Format, K und sechs Ziffern beziehungsweise A und fünf Ziffern. Auch die Kommentare stimmen mit den Data Contracts überein: `dim_kunde` ist vertraulich, `dim_artikel` intern, beide in Version 1.0.

</details>
