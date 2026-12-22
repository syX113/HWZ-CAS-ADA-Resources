# Grenzfälle zwischen den Layers

Aufgabe: [tag06_data_engineering/kurzuebung-1_grenzfaelle-zwischen-layers.ipynb](../../tag06_data_engineering/kurzuebung-1_grenzfaelle-zwischen-layers.ipynb)

<details>
<summary><strong>Tipp 1</strong></summary>

Stellen Sie je Fall zwei Fragen. Wird etwas verändert, entfernt oder neu berechnet? Gilt die Regel für alle Auswertungen oder nur für eine? Die zweite Frage trennt CORE von MART. RAW hält fest, was geliefert wurde.

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

- Fall 1: Das Altsystem ist ein Kassensystem ohne Kundenstamm. Ist eine fehlende Kundennummer dort ein Fehler?
- Fälle 2 und 5: Wozu soll der Raw Layer unverändert bleiben, und welche Pflicht geht vor?
- Fall 3: Lässt sich der gelieferte Zeitpunkt aus der Ortszeit wiederherstellen?
- Fall 4: Ist der Betrag einer Position schon eine Kennzahl, oder entsteht sie erst mit der Summe?

</details>

<details>
<summary><strong>Lösung</strong></summary>

Lösungs-Notebook: [kurzuebung-1_grenzfaelle-zwischen-layers_loesung.ipynb](kurzuebung-1_grenzfaelle-zwischen-layers_loesung.ipynb)

| Fall | vertretbar | nicht vertretbar |
|---|---|---|
| 1 Zeilen ohne Kundennummer | CORE behält und kennzeichnet sie, MART entscheidet je Auswertung | in RAW oder CORE entfernen |
| 2 korrigierte Nachlieferung | RAW behält beide Fassungen, CORE verwendet die neueste | die erste Fassung überschreiben |
| 3 Schweizer Kalendertag | CORE ergänzt den Tag und behält `zeitpunkt_utc`; MART, solange nur ein Dashboard ihn braucht | in RAW umrechnen oder UTC durch eine Ortszeit ersetzen |
| 4 Umsatz für Controlling und CRM-Team | CORE rechnet den Betrag je Position, MART bildet die beiden Summen | den Betrag in RAW rechnen oder die Summen in CORE bilden |
| 5 Löschbegehren | in RAW, CORE und MART löschen und die Löschung festhalten | nur in MART löschen, RAW unverändert lassen |

### Fall 1: Zeilen ohne Kundennummer

Die Zeilen bleiben. Auf sie entfallen 16.1 % des Umsatzes ohne Gutschriften; wer sie im Core Layer entfernt, verliert diesen Betrag ohne Meldung. In einem Kassensystem ohne Kundenstamm ist eine fehlende Nummer der Normalfall eines Verkaufs ohne Kundenkonto.

CORE kennzeichnet die Zeilen oder ordnet sie einem Platzhalter «unbekannt» zu, wie es Tag 7 in der Kundendimension macht. Umsatzberichte zählen sie mit, Kundenauswertungen weisen sie getrennt aus.

Die Behauptung aus dem Team stimmt nicht. Nur 1'053 der 127'216 Zeilen tragen einen Code für Porto, Gebühren oder Ähnliches, und die meisten dieser Codes gibt es auch mit Kundennummer:

| Code | Bedeutung | ohne Kundennummer | mit Kundennummer |
|---|---|---:|---:|
| `DOT` | Porto für Webbestellungen | 678 | 15 |
| `M` | manuelle Buchung | 106 | 451 |
| `S` | Muster | 63 | 0 |
| `POST` | Porto | 59 | 1'145 |
| `AMAZONFEE` | Gebühr | 32 | 0 |
| `BANK CHARGES` | Bankspesen | 25 | 11 |

Soll etwas wegfallen, weil es kein Verkauf ist, gehört eine Regel dafür in CORE. Sie stützt sich dann auf den Artikelcode, denn die fehlende Kundennummer sagt darüber nichts aus.

### Fall 2: Korrigierte Nachlieferung

RAW legt die zweite Fassung als eigene Lieferung mit eigener Checksum und eigenem Lauf ab, die erste bleibt liegen. CORE verwendet je Datei die neueste Fassung, MART rechnet den 5. März neu. So lässt sich ein Bericht aus dem März, der auf der ersten Fassung beruht, auch später noch erklären. Eine Versionierung im Object Storage leistet dasselbe, solange die erste Fassung abrufbar bleibt.

Welcher Stand gilt, bestimmt also CORE. RAW zeigt nur, was wann geliefert wurde.

### Fall 3: Schweizer Kalendertag

CORE ergänzt eine Spalte mit dem Tag in Europe/Zurich und behält `zeitpunkt_utc`. Das Marketing stellt Events und Bestellungen einander gegenüber, beide Seiten brauchen deshalb dieselbe Tagesgrenze. Tag 8 legt sie ebenso fest. Braucht nur ein einzelnes Dashboard den Schweizer Tag und verbindet ihn mit nichts anderem, genügt MART.

Auch die zweite Behauptung aus dem Team stimmt nicht. 38'042 der 828'407 Events, das sind 4.6 %, fallen in Schweizer Zeit auf einen anderen Kalendertag, 92 davon schon ins Jahr 2026. Und am 26. Oktober gibt es die Stunde von 2 bis 3 Uhr zweimal; 326 Events dieser Stunde lassen sich ohne Angabe der Zeitzone nicht eindeutig in UTC zurückrechnen.

### Fall 4: Umsatz für Controlling und CRM-Team

Der Betrag je Position entsteht in CORE, aus typisierter Menge und umgewandeltem Preis. Er ist ein Attribut der Position, und beide Auswertungen brauchen ihn gleich. Rechnet ihn jeder Mart selbst, steht dieselbe Regel zweimal im Code und kann auseinanderlaufen. Eine Kennzahl entsteht erst durch die Verdichtung, deshalb liegen die Summe je Tag und Kategorie und die Summe je Kunde in MART.

Definieren Controlling und CRM-Team den Betrag verschieden, etwa brutto und netto, gehört der abweichende Teil in MART. Der gemeinsame Teil bleibt in CORE.

### Fall 5: Löschbegehren

Die Unveränderlichkeit von RAW ist eine Designregel, die Löschung eine gesetzliche Pflicht, und die geht vor. Zwei Wege sind üblich:

- Die Zeilen des Kunden werden in RAW, CORE und MART gelöscht, betroffene Dateien neu geschrieben und die Löschung ohne Personendaten im Log festgehalten.
- Personendaten liegen von Anfang an getrennt und verschlüsselt. Gelöscht wird dann der Schlüssel. Das muss vor dem ersten Laden entschieden sein.

Verlangen Aufbewahrungspflichten für Buchungsbelege, dass Bestelldaten erhalten bleiben, bleiben sie ohne Bezug zur Person.

### Fürs Plenum (8 Minuten)

Zuerst je Fall Handzeichen für RAW, CORE oder MART, danach die Fälle mit der grössten Uneinigkeit besprechen.

1. Mit welcher Frage lässt sich CORE von MART trennen?
2. Wann darf RAW verändert werden, und was muss dann zusätzlich geschehen?
3. Welche Entscheidung lässt sich nach dem ersten Laden nicht mehr nachholen?

</details>
