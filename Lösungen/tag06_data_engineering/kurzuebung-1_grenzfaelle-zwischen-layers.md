# Grenzfälle zwischen den Layers

Aufgabe: [tag06_data_engineering/kurzuebung-1_grenzfaelle-zwischen-layers.ipynb](../../tag06_data_engineering/kurzuebung-1_grenzfaelle-zwischen-layers.ipynb)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Stellen Sie je Fall zwei Fragen. Wird etwas verändert, entfernt oder neu berechnet? Und
gilt die Regel für alle Auswertungen oder nur für eine? Die zweite Frage trennt CORE von
MART. RAW hält fest, was geliefert wurde.

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

Fall 1: Ist eine fehlende Kundennummer in einem Kassensystem ohne Kundenstamm ein Fehler
oder eine Eigenschaft? Fall 3: Wenden Sie die Prüffrage der verlustfreien Typisierung auf
die Ortszeit an: Lässt sich der gelieferte Wert aus ihr wiederherstellen? Fälle 4 und 5:
Welche der drei Begründungen für den unveränderlichen Raw Layer trägt hier, und welche
Pflicht geht ihr vor?

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Ergebnis

| Fall | vertretbar | nicht vertretbar |
|---|---|---|
| 1 Zeilen ohne Kundennummer | CORE behält sie und kennzeichnet die fehlende Nummer, MART entscheidet je Auswertung | in CORE oder RAW entfernen |
| 2 Positionsbetrag | CORE als Spalte für alle Auswertungen; MART, solange nur eine Auswertung ihn braucht | in RAW berechnen; «ohne Stornierungen» schon in CORE |
| 3 Schweizer Kalendertag | CORE ergänzt den Tag in Europe/Zurich und behält `zeitpunkt_utc`; MART, wenn nur ein Dashboard ihn braucht | in RAW umrechnen; UTC durch eine Ortszeit ohne Zeitzone ersetzen |
| 4 korrigierte Nachlieferung | RAW behält beide Fassungen mit Checksum und Lauf, CORE verwendet die neueste | die erste Fassung überschreiben |
| 5 Löschbegehren | RAW, CORE und MART löschen, als dokumentierte Ausnahme; oder Personendaten von Anfang an getrennt und verschlüsselt ablegen | nur in MART löschen; RAW unverändert lassen |

Die Prüfzellen liefern dazu:

- Die 127'216 Zeilen ohne Kundennummer tragen 16.1 % des Umsatzes ohne Gutschriften.
  Porto, Gebühren und manuelle Buchungen gibt es auf beiden Seiten, siehe Tabelle.
- 38'042 der 828'407 Events, 4.6 %, fallen in Schweizer Zeit auf einen anderen Tag; 92
  gehören in Schweizer Zeit schon ins Jahr 2026. 326 Events vom 26. Oktober liegen in der
  Stunde von 2 bis 3 Uhr, die es an diesem Tag zweimal gibt. Ohne Angabe der Zeitzone
  lassen sie sich nicht eindeutig in UTC zurückrechnen.

| Code | Bedeutung | Zeilen ohne Kundennummer | Zeilen mit Kundennummer |
|---|---|---:|---:|
| `DOT` | Porto für Webbestellungen | 678 | 15 |
| `M` | manuelle Buchung | 106 | 451 |
| `S` | Muster | 63 | 0 |
| `POST` | Porto | 59 | 1'145 |
| `AMAZONFEE` | Gebühr | 32 | 0 |
| `BANK CHARGES` | Bankspesen | 25 | 11 |

### Mögliche Lösungen

#### Fall 1: Zeilen ohne Kundennummer

Variante A: CORE behält alle Zeilen, ordnet die fehlende Kundennummer einem Platzhalter
«unbekannt» zu und kennzeichnet sie. Umsatzberichte zählen sie mit, Kundenauswertungen
weisen sie getrennt aus. Variante B: CORE lässt die Kundennummer leer und kennzeichnet nur;
der Platzhalter entsteht erst in der Dimension an Tag 7. In beiden Varianten geht kein
Umsatz verloren, und jede Auswertung sieht, was ihr fehlt.

Kipppunkt: Wäre bekannt, dass Zeilen ohne Kundennummer keine Verkäufe sind, gehörte eine
Regel dafür in CORE, aber auf dem Artikelcode, nicht auf der Kundennummer.

#### Fall 2: Positionsbetrag

Variante A: CORE rechnet den Betrag je Position, eine Regel an einer Stelle; Tag 8 macht
es so. Variante B: MART rechnet ihn, CORE liefert typisierte Menge und umgewandelten
Preis. B ist vertretbar, solange nur eine Auswertung den Betrag braucht.

Kipppunkt: Sobald zwei Auswertungen den Betrag verschieden definieren, etwa brutto und
netto, gehört der abweichende Teil in MART; der gemeinsame Teil bleibt in CORE.

#### Fall 3: Schweizer Kalendertag

Variante A: CORE ergänzt eine Spalte mit dem Tag in Europe/Zurich und behält
`zeitpunkt_utc`. Shop und Event Stream verwenden dieselbe Tagesgrenze; Tag 8 legt es so
fest. Variante B: MART leitet den Tag ab, wenn nur ein einzelnes Dashboard ihn braucht.

Kipppunkt: Sobald Events und Bestellungen zusammen ausgewertet werden, gehört der Tag in
CORE.

#### Fall 4: Korrigierte Nachlieferung

RAW legt die zweite Fassung als eigene Lieferung mit eigener Checksum und eigenem Lauf
ab; die erste bleibt. CORE verwendet je Datei die neueste Fassung, MART rechnet die
betroffenen Tage neu. Gleichwertig ist eine Versionierung im Object Storage, solange die
erste Fassung abrufbar bleibt. Ein Bericht aus dem März beruht auf der ersten Fassung und
bleibt so erklärbar.

Kipppunkt: Enthält die erste Fassung Personendaten, die gelöscht werden müssen, gilt
Fall 5.

#### Fall 5: Löschbegehren

Die Unveränderlichkeit ist eine Designregel, die Löschpflicht eine gesetzliche Pflicht;
die Pflicht geht vor. Variante A: Die Zeilen des Kunden werden in RAW, CORE und MART
gelöscht, betroffene Dateien neu geschrieben und die Löschung ohne Personendaten im Log
festgehalten. Variante B: Personendaten werden schon beim Laden getrennt und
verschlüsselt abgelegt; gelöscht wird der Schlüssel. B muss vor dem ersten Laden
entschieden sein.

Kipppunkt: Aufbewahrungspflichten für Buchungsbelege können verlangen, Bestelldaten zu
behalten; dann bleiben sie, aber ohne Bezug zur Person.

### Kriterien einer guten Antwort

- Sie nennt die Regel der Designtabelle, die den Ausschlag gibt.
- Sie trennt «für alle Auswertungen gleich» (CORE) von «für eine Auswertung» (MART).
- Sie verliert nichts ohne Meldung: Was nicht zählt, wird gekennzeichnet und beziffert.
- Sie nennt einen Kipppunkt, der sich überprüfen lässt.

### Typische Denkfehler

- «Unvollständig heisst fehlerhaft.» Im Kassensystem ohne Kundenstamm ist die fehlende
  Kundennummer der Normalfall eines Verkaufs ohne Kundenkonto.
- «Ein Betrag ist eine Kennzahl, also MART.» Eine Kennzahl entsteht durch Verdichtung;
  der Betrag einer Position ist ein Attribut dieser Zeile.
- «Ortszeit ist verlustfrei.» Am Ende der Sommerzeit gibt es eine Stunde zweimal.
- «RAW zeigt den aktuellen Stand.» RAW zeigt, was geliefert wurde; den geltenden Stand
  bestimmt CORE.
- «Unveränderlich heisst ausnahmslos.» Eine gesetzliche Pflicht geht einer Designregel
  vor; die Ausnahme wird dokumentiert.

### Leitfragen für die Besprechung

Ablauf: je Fall Handzeichen für RAW, CORE oder MART, dann die Fälle mit der grössten
Uneinigkeit besprechen.

1. Bei welchem Fall lagen die Paare am weitesten auseinander, und welche Begründung hat
   überzeugt?
2. Welche eine Frage trennt CORE von MART?
3. Wann darf RAW verändert werden, und was muss dann zusätzlich geschehen?
4. Welche Entscheidung muss vor dem ersten Laden fallen, weil sie sich später nicht
   nachholen lässt?

Vollständiger Lösungsweg mit Ausgaben:
[kurzuebung-1_grenzfaelle-zwischen-layers_loesung.ipynb](kurzuebung-1_grenzfaelle-zwischen-layers_loesung.ipynb)

</details>
