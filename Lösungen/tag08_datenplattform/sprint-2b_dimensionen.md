# Sprint 2b: Dimensionen

Aufgabe: [tag08_datenplattform/sprint-2b_dimensionen.md](../../tag08_datenplattform/sprint-2b_dimensionen.md)

## Aufgabe 4.1: Dimension laden

| Team | Tipps und Lösung | Lösungs-SQL |
|---|---|---|
| A | [sql/30_mart/team-a_dim_kunde.md](sql/30_mart/team-a_dim_kunde.md) | [team-a_dim_kunde_loesung.sql](sql/30_mart/team-a_dim_kunde_loesung.sql) |
| B | [sql/30_mart/team-b_dim_artikel.md](sql/30_mart/team-b_dim_artikel.md) | [team-b_dim_artikel_loesung.sql](sql/30_mart/team-b_dim_artikel_loesung.sql) |
| C | [sql/30_mart/team-c_dim_lager.md](sql/30_mart/team-c_dim_lager.md) | [team-c_dim_lager_loesung.sql](sql/30_mart/team-c_dim_lager_loesung.sql) |
| D | [sql/30_mart/team-d_dim_grund.md](sql/30_mart/team-d_dim_grund.md) | [team-d_dim_grund_loesung.sql](sql/30_mart/team-d_dim_grund_loesung.sql) |

## Aufgabe 4.2: Type 2 auch auf dem Ort?

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Der Ort fehlt in einzelnen Abzügen und steht im nächsten Abzug wieder da.
Was zählt eine Regel «neue Version, wenn sich `ort` unterscheidet» bei einem
Kunden mit den Abzügen Bern, leer, Bern?

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Ergebnis

Mit Type 2 auch auf `ort` entstehen 116'917 statt 116'682 Versionen (ohne
Platzhalter), also 235 zusätzliche. Die Query zeigt 0 Ortswechsel zwischen
zwei bekannten Orten. Jede der 235 Versionen entsteht aus einer Lücke: Der Ort
fehlt in einem Abzug und ist im nächsten wieder derselbe. Ein Umzug kommt in
den Daten nicht vor.

Entscheidung: Der Vorschlag wird abgelehnt. `ort` bleibt Type 1 mit dem
letzten bekannten Wert (`LAST_VALUE(ort IGNORE NULLS)`). Type 2 würde 235
Versionen ohne fachliche Bedeutung erzeugen, und eine Auswertung nach Region
fände Kunden, die scheinbar zweimal umgezogen sind. Wird die Frage nach Umzügen
später wichtig und liefert das CRM echte Wechsel, ändert sich der Data Contract:
`ort` als Type 2 ist ein Breaking Change, Version 2.0, weil sich der SCD-Typ
ändert (`change_policy` in `vertraege/dim_kunde.yml`).

### Begründung

Die Query vergleicht mit `<>`; ein Vergleich mit `NULL` ist nie wahr, die
Lücken zählen also nicht mit. Die Variante mit 235 Versionen vergleicht mit
`IS DISTINCT FROM` und zählt jede Lücke als Änderung.

Tag 6 zählt mit Type 2 auf Ort und Segment 116'922 Versionen, fünf mehr. Der
Unterschied liegt allein beim Text 'nan': Tag 6 liest ihn als Wert, Tag 8 macht
wie Tag 7 daraus `NULL`, weil 'nan' kein Ortsname ist. Fünf Kunden wechseln bei
gleichem Segment zwischen leerem Ort und 'nan', viermal von 'nan' zu leer und
einmal umgekehrt; für Tag 8 ist das keine Änderung. Die Dublettenregel wirkt
nicht: Die 114 doppelten Zeilen unterscheiden sich nur in der Schreibweise des
Namens, und die Zeile in Grossbuchstaben steht nie zuerst.

### Typische Denkfehler

- «Mehr Historie schadet nicht.» Jede Version ohne
  Änderung vervielfacht die Zeilen und täuscht eine Änderung vor.

</details>

## Aufgabe 4.3: Neu aufbauen oder nachführen

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Spielen Sie Fassung 1 für einen Artikel durch, der heute die Nummer 20'000
trägt. Welche Nummer trägt er morgen, wenn vor ihm ein neuer Artikel
einsortiert wird? Worauf zeigt dann die Zeile in `fakt_ansicht`, die gestern
mit 20'000 geladen wurde?

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Ergebnis

**Fassung 1** vergibt bei jedem Lauf alle Keys neu. Der neue Artikel
schiebt jeden Artikel, der alphabetisch nach ihm kommt, um eine Nummer nach
hinten. Die gestern geladenen Zeilen von `fakt_ansicht` behalten ihre alten
Nummern und zeigen danach auf den jeweils vorangehenden Satz, also auf einen
anderen Artikel oder eine andere Preisversion. Kein Fehler wird gemeldet;
Kategorie und Preis dieser Ansichten sind falsch. Der
nächste `MERGE` auf dem Grain findet die alten Kombinationen nicht mehr und
fügt die Ansichten mit neuen Nummern ein zweites Mal ein.

**Fassung 2** lässt bestehende Sätze unverändert. Der neue Artikel erhält den
nächsten Wert der Sequenz, alle anderen behalten ihren Key. Die Fact
Table bleibt richtig.

### Begründung

An Tag 7 genügte Fassung 1, weil jeder Lauf Dimension und Fact Table gemeinsam
neu aufbaute: Die Keys änderten sich, aber beide Seiten änderten sich
zusammen. An Tag 8 wird `fakt_ansicht` nachgeführt, nicht neu aufgebaut.
Entscheidung: Fassung 2.

</details>

## Aufgabe 4.4: Review 2, Assertions gegenseitig prüfen

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Stellen Sie sich zu jeder Assertion eine Bestellung vom 3. März vor, die
über `bestelltag >= gueltig_ab AND bestelltag < gueltig_bis` anschliesst. Wie
viele Versionen findet sie, wenn die Assertion verletzt ist?

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

Zwei Zeiträume `[a_ab, a_bis)` und `[b_ab, b_bis)` haben einen gemeinsamen
Tag, wenn jeder beginnt, bevor der andere endet.

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Ergebnis

Lücke: `a.gueltig_ab < b.gueltig_bis AND b.gueltig_ab < a.gueltig_bis`.

| Assertion | Fehler, den sie fängt | Folge in der Fact Table |
|---|---|---|
| Surrogate Key eindeutig | zwei Sätze mit demselben Key, etwa nach einem doppelt eingefügten Platzhalter oder einem `ROW_NUMBER()` je Teilmenge | Eine Fact-Zeile trifft zwei Sätze; Kennzahlen zählen doppelt. |
| genau ein aktueller Satz je Business Key | alte Version nicht abgeschlossen oder keine aktuelle Version | Auswertungen «nach aktuellem Stand» zählen einen Kunden doppelt oder gar nicht. |
| keine Überschneidung | zwei Versionen gelten am selben Tag | Ein Fact dieses Tages trifft beide Versionen: Fan-out, die Summe wächst. |
| keine Lücke | zwischen zwei Versionen liegt ein Tag ohne Version | Ein Fact dieses Tages findet keine Version und landet bei `-1`, obwohl der Kunde bekannt ist. |

Die Zusatzprüfung «kein leerer Zeitraum» findet Versionen mit `gueltig_ab >=
gueltig_bis`, die keinen einzigen Tag gelten.

Ergebnis der Prüfung: Alle Zeilen zeigen 0, für `dim_kunde` wie für
`dim_artikel`. Platzhalter vollständig (`-1` und `-2` in `dim_kunde`, `-1` in
`dim_artikel`), kein Key ausserhalb des Formats K und sechs Ziffern
beziehungsweise A und fünf Ziffern. Die Kommentare stimmen mit den Data Contracts
überein: `dim_kunde` vertraulich, `dim_artikel` intern, beide in Version 1.0.

Tipps, Lösung und Begründung zur Datei:
[sql/40_qualitaet/scd2_assertions.md](sql/40_qualitaet/scd2_assertions.md).

</details>
