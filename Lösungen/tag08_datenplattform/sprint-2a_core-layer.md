# Sprint 2a: Core Layer

Aufgabe: [tag08_datenplattform/sprint-2a_core-layer.md](../../tag08_datenplattform/sprint-2a_core-layer.md)

## Aufgabe 3.1: Core Layer aufbauen

| Team | Tipps und Lösung | Lösungs-SQL |
|---|---|---|
| A | [sql/20_core/team-a_bestellung_kunde.md](sql/20_core/team-a_bestellung_kunde.md) | [team-a_bestellung_kunde_loesung.sql](sql/20_core/team-a_bestellung_kunde_loesung.sql) |
| B | [sql/20_core/team-b_event_artikel.md](sql/20_core/team-b_event_artikel.md) | [team-b_event_artikel_loesung.sql](sql/20_core/team-b_event_artikel_loesung.sql) |
| C | [sql/20_core/team-c_bestand.md](sql/20_core/team-c_bestand.md) | [team-c_bestand_loesung.sql](sql/20_core/team-c_bestand_loesung.sql) |
| D | [sql/20_core/team-d_retoure.md](sql/20_core/team-d_retoure.md) | [team-d_retoure_loesung.sql](sql/20_core/team-d_retoure_loesung.sql) |

## Aufgabe 3.2: Bereinigen oder verwerfen

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Fragen Sie je Fall: Ist der richtige Wert eindeutig bekannt? Dann lässt er
sich korrigieren. Trägt die Zeile Information, die sonst fehlt? Dann wird sie
behalten. Verwerfen bleibt für Zeilen, die nichts Neues enthalten.

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

Die Kosten der Komma-Preise stehen in der letzten Query des Gerüsts von
Team A: `valid_revenue` gegen `revenue_if_dropped`.

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Ergebnis

| Fall | Entscheidung | Begründung und Kosten |
|---|---|---|
| 12 Preise mit Dezimalkomma | korrigieren, kennzeichnen (`hatte_komma`) | `12,50` meint eindeutig 12.50. Verwerfen kostete 985.52 CHF gültigen Umsatz: 4'298'437.86 statt 4'299'423.38. |
| 141 Positionen ohne Bestellung | kennzeichnen (`hat_bestellung`), behalten, nicht in die Fact Table | Ohne Bestellung fehlen Tag, Kunde und Kanal. 123 stammen aus der leeren Datei vom 12.2.: Nachlieferung beim Shop anfordern. 18 tragen Nummern B99...: Rückfrage an die Quelle. |
| 25 Bestellungen ohne Status | behalten, als nicht storniert zählen | Storniert ist, was als storniert erfasst ist. `COALESCE(status = 'storniert', FALSE)` hält die Regel fest; die 25 Bestellungen tragen 1'963.35 CHF zum Umsatz bei (Tag 7). |
| Kundendubletten 37, 38, 39 | verwerfen | Die zweite Zeile unterscheidet sich nur in der Schreibweise des Namens. Behalten wird die normale Schreibweise; 114 Zeilen fallen weg, 262'878 werden 262'764. |
| 53 Retouren ohne Bestellung | kennzeichnen (`ist_ohne_bestellbezug`), behalten | Die Retoure ist geschehen, der Retourwert von 5'836.40 CHF ist echt. Nur der Bezug fehlt. |

Jede Entscheidung steht im Kopfkommentar der Datei, mit der Zahl, die sie
betrifft. Verworfen wird hier nur, was keine eigene Information trägt.

### Typische Denkfehler

- Positionen ohne Bestellung löschen. Damit
  verschwindet auch der Hinweis auf die leere Datei vom 12.2.; behält man sie
  gekennzeichnet, lässt sich nach einer Nachlieferung prüfen, ob sie nun eine
  Bestellung finden.

</details>

## Aufgabe 3.3: Zwei Zahlen für Sessions

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Spielen Sie den Fall auf einem Zeitstrahl durch: Event um 10.00 Uhr,
nächstes um 10.50 Uhr. Wie viele Sessions nach der 30-Minuten-Regel? Und
wenn ein Late Event um 10.25 Uhr eintrifft?

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Ergebnis

Keine der beiden Zahlen ist falsch. Es sind zwei Definitionen: `sitzung_id`
folgt der Regel des Tracking-Werkzeugs, die die Plattform nicht kennt;
`core.event_sitzung` folgt der Regel aus Tag 7, die die Plattform selbst
festlegt. Fällt ein Late Event mitten in eine Pause von 50 Minuten, werden
daraus zwei Pausen von je rund 25 Minuten: Nach der 30-Minuten-Regel
verschmelzen zwei Sessions zu einer, die Zahl sinkt um eins. Die Zahl laut
Quelle bleibt gleich, solange das Late Event eine bekannte `sitzung_id`
trägt. Welche Zählweise gilt, steht im Kommentar von `core.event_sitzung`;
geht die Zahl an andere, gehört die Regel in einen Data Contract. Eine
Kennzahl «Sessions» ohne Definition ist nicht vergleichbar.

Nach allen drei Nachlieferungen: 206'073 Sessions nach der 30-Minuten-Regel,
184'048 laut Quelle.

### Typische Denkfehler

- Eine Zahl, die sich nach einer Nachlieferung
  verringert, für einen Fehler halten. Bei einer abgeleiteten Grösse wie der
  Session ist das erwartbar.

</details>
