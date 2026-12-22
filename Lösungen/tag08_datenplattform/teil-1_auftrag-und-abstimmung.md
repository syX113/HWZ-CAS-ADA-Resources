# Teil 1: Auftrag und Abstimmung

Aufgabe: [tag08_datenplattform/teil-1_auftrag-und-abstimmung.md](../../tag08_datenplattform/teil-1_auftrag-und-abstimmung.md)

## Aufgabe 1.1: Bus Matrix

<details>
<summary><strong>Tipp 1</strong></summary>

Gehen Sie je Fact Table vom Grain aus: Welche Fragen soll eine Zeile beantworten können (wann, was, wer, über welchen Weg, wo, warum)? Jede dieser Fragen ist eine Dimension.

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

Eine Retoure hat einen Tag, einen Artikel, einen Kunden, einen Grund und ein Lager. Ein Tagesbestand hat keinen Kunden und keinen Kanal. Zählen Sie bei der Abhängigkeit nur die Dimensionen, die ein anderes Team oder das Plattform-Team baut.

</details>

<details>
<summary><strong>Lösung</strong></summary>

| Prozess (Team) | Fact Table | Grain | Kennzahlen und Art | `dim_datum` | `dim_artikel` | `dim_kunde` | `dim_kanal` | `dim_lager` | `dim_grund` | Summe |
|---|---|---|---|---|---|---|---|---|---|---:|
| Bestellung (A) | `fakt_bestellung` | eine Zeile je Bestellposition | `umsatz`, `menge`: additiv | x | x | x | x | | | 4 |
| Produktansicht (B) | `fakt_ansicht` | eine Zeile je Tag, Besucher, Artikel und Kanal | `ansichten`: additiv | x | x | x | x | | | 4 |
| Lagerbestand (C) | `fakt_lagerbestand` | eine Zeile je Tag, Artikel und Lager | `bestand`: semi-additiv | x | x | | | x | | 3 |
| Retoure (D) | `fakt_retoure` | eine Zeile je Retoure | `retourwert`, `menge`: additiv | x | x | x | | x | x | 5 |
| **Summe** | | | | 4 | 4 | 3 | 2 | 2 | 1 | 16 |
| **erstellt von** | | | | Plattform | B | A | Plattform | C | D | |

### Zwei Kreuze, die zu reden geben (Frage 1)

`fakt_ansicht` braucht `dim_kunde`, obwohl viele Besucher nicht angemeldet sind. Die angemeldeten tragen eine `kunde_id`, die übrigen erhalten den Platzhalter `-2` (Aufgabe 1.4). `fakt_retoure` braucht `dim_kanal` nicht: Die Retoure führt keinen Kanal, er liesse sich nur über die Bestellung ableiten.

### Abstimmung und Abhängigkeit (Fragen 2 bis 4)

Die meiste Abstimmung verlangt `dim_artikel`. Alle vier Fact Tables verwenden sie, sie ist historisiert, und Team B baut sie erst in Sprint 2b. `dim_datum` hat dieselbe Spaltensumme, steht aber schon vor Sprint 1 bereit.

Ohne die eigene Dimension braucht Team A drei fremde Dimensionen, B ebenfalls drei, C zwei und D vier. Am stärksten hängt also Team D von den anderen ab.

Abgestimmt wird nach der Spaltensumme, zuerst `dim_artikel` und `dim_datum`, dann `dim_kunde`, danach `dim_kanal` und `dim_lager`. `dim_grund` verwendet nur Team D, es entscheidet allein.

Für die Frage der Leitung E-Commerce teilen sich `fakt_bestellung` und `fakt_ansicht` vier Dimensionen: `dim_datum`, `dim_artikel`, `dim_kunde` und `dim_kanal`. Die Auswertung in Sprint 4 braucht davon die ersten beiden.

</details>

## Aufgabe 1.2: Beschlüsse zur eigenen Dimension

<details>
<summary><strong>Tipp 1</strong></summary>

Zwei Fragen je Spalte: Braucht eine Auswertung sie? Und wenn sich der Wert ändert, soll eine Kennzahl der Vergangenheit beim alten oder beim neuen Wert stehen?

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

Type 2 lohnt sich nur für Attribute, nach denen ausgewertet wird und deren neue Werte eine echte Änderung sind. Ein Wert, der in einem Abzug fehlt und in den anderen gleich dasteht, hat sich nicht geändert. Spalten mit Personenbezug, die keine Auswertung braucht, bleiben in CORE.

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Team A, `dim_kunde`

| Spalte | aufnehmen | Type | Begründung |
|---|---|---|---|
| `kunde_id` | ja | Business Key | verbindet Abzüge, Bestellungen, Events und Retouren |
| `name`, `email` | nein | | keine Auswertung braucht sie, und beide weisen direkt auf eine Person |
| `alter` | ja, als `alter_jahre` | 1 | `ALTER` ist ein reserviertes Wort |
| `geschlecht` | ja | 1 | Auswertungsmerkmal, Stand des letzten Abzugs |
| `ort` | ja | 1 | letzter bekannter Wert; ein fehlender Ort ist kein Umzug (Aufgabe 4.2) |
| `plz` | nein | | Ort und Region genügen; die Postleitzahl macht Personen leichter wiedererkennbar |
| `region`, `land` | ja | 1 | `land` vereinheitlicht: 16 Schreibweisen, 14 Länder |
| `akquisitionskanal` | ja | 1 | ändert sich fachlich nicht |
| `segment` | ja | 2 | 22'639 Wechsel zwischen den Abzügen; ein Umsatz soll beim Segment stehen, das am Bestelltag galt |
| `erfasst_am` | ja | 1 | Beginn der ersten Version |

### Team B, `dim_artikel`

| Spalte | aufnehmen | Type | Begründung |
|---|---|---|---|
| `artikel_id` | ja | Business Key | Format A und fünf Ziffern |
| `bezeichnung`, `marke`, `kategorie`, `abteilung` | ja | 1 | eine Korrektur gilt rückwirkend; 60 Artikel ohne Kategorie |
| `listenpreis` | ja | 2 | 16'014 Artikel haben mehr als einen Preisstand; eine Ansicht soll den Preis ihres Tages tragen |
| `einstandspreis` | nein | | Einkaufskonditionen; mit dieser Spalte wäre die ganze Dimension als vertraulich einzustufen |
| `sku` | nein | | zweite Nummer für die Logistik |
| `lager_id` | nein | | gehört zum Prozess Lagerbestand |

### Team C, `dim_lager`

`lager_id` ist der Business Key; `bezeichnung`, `breitengrad` und `laengengrad` sind Type 1. Ein Verteilzentrum zieht nicht um, und eine neue Bezeichnung ersetzt die alte.

### Team D, `dim_grund`

`grund_id` ist der Business Key; `bezeichnung` und `obergruppe` sind Type 1, denn ein umformulierter Grund meint dasselbe.

Als Datum von `fakt_retoure` gilt der Retourentag `retourdatum`, wie im ersten Entwurf der Kurzübung «Retourenquote je Monat» an Tag 7. Mit ihm plant die Logistik das Retourenlager, und auf ihm gilt der Ladeschnitt: 8'357 der 8'581 Retouren liegen im Geschäftsjahr. Vertretbar wäre zusätzlich der Bestelltag, also `dim_datum` in zwei Rollen; das Modell des Tages führt ihn nicht. Die Retourenquote steht nicht als Spalte in `fakt_retoure`, sie entsteht in einer Query über `fakt_retoure` und `fakt_bestellung`.

### Weshalb nicht überall Type 2

Jede Version vervielfacht die Zeilen und verlangt in jedem Join den Zeitraum. Für `ort` brächte Type 2 auch fachlich nichts: Die Daten enthalten keinen einzigen Wechsel zwischen zwei bekannten Orten, nur Lücken (Aufgabe 4.2).

</details>

## Aufgabe 1.3: Ein Vorgang, zwei Kalendertage

<details>
<summary><strong>Tipp 1</strong></summary>

Am 1. März gilt in Zürich noch Winterzeit, UTC plus eine Stunde. Rechnen Sie den UTC-Timestamp in Schweizer Zeit um.

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

Zur Schätzung: Auf den Vortag fallen in UTC alle Bestellungen aus der ersten Stunde nach Mitternacht, im Sommer aus den ersten beiden. Der Webshop ist rund um die Uhr offen. Welcher Teil der 58'110 Bestellungen fällt etwa in diese Zeit?

</details>

<details>
<summary><strong>Lösung</strong></summary>

Mit dem eigenen Timestamp fällt die Ansicht auf den 28. Februar und die Bestellung auf den 1. März. Die Plattform leitet den Tag deshalb für alle Systeme in Europe/Zurich ab.

### Der Monatswechsel (Fragen 1 und 2)

`2025-02-28T23:40:00Z` ist in Zürich der 1. März, 00.40 Uhr. Schneidet Team B das Datum aus dem UTC-Timestamp ab, zählt die Ansicht zum Februar und die Bestellung zum März. Der Februar zeigt dann eine Ansicht ohne Umsatz, der März einen Umsatz ohne Ansicht, und der Umsatz je Ansicht ist in beiden Monaten verzerrt.

### Betroffene Bestellungen (Frage 3)

Es sind Tausende: 4'760 der 58'110 Bestellungen (8.2 %), rund jede zwölfte. Sie liegen in Lokalzeit zwischen Mitternacht und 01.00 Uhr (Winter) oder 02.00 Uhr (Sommer) und fielen in UTC auf den Vortag. Bei den Ansichten sind es 10'053.

### Regel der Plattform (Frage 4)

Timestamps bleiben in UTC gespeichert, und der Tag wird für alle Teams gleich abgeleitet:

```sql
TO_DATE(CONVERT_TIMEZONE('UTC', 'Europe/Zurich', zeitpunkt_utc))
```

Das Shop-Backend liefert schon Lokalzeit; dort ist der Tag das Datum von `bestelldatum`.

</details>

## Aufgabe 1.4: Gemeinsame Werte

<details>
<summary><strong>Tipp 1</strong></summary>

Was soll eine Auswertung nach Kanal zeigen, und was soll erhalten bleiben, wenn später jemand fragt, woher ein Wert stammt?

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

In `kanal.csv` leisten zwei Spalten Verschiedenes: `kanal_id` passt zum Wert der Quelle, `bezeichnung` ist für die Auswertung da. Bei den Kunden hilft die Frage, ob eine spätere Lieferung den fehlenden Wert nachreichen könnte.

</details>

<details>
<summary><strong>Lösung</strong></summary>

Search und Adwords bleiben zwei Sätze mit derselben Bezeichnung. Eine Ansicht ohne `kunde_id` erhält einen eigenen Platzhalter.

### Search und Adwords (Frage 1)

`dim_kanal` führt je Wert der Quelle einen Satz, beide mit der `bezeichnung` «Bezahlte Suche». Der Join bleibt einfach (`kanal_id = kanal`), die Herkunft bleibt sichtbar, und ausgewertet wird nach `bezeichnung`. Insgesamt hat `dim_kanal` 8 Sätze, 7 Kanäle mit 6 verschiedenen Bezeichnungen und den Platzhalter.

Würde Search in Adwords umbenannt, stünde in der Fact Table ein Wert, den das Shop-Backend nie geliefert hat, und der Abgleich mit der Quelle ginge nicht mehr auf.

### Ansichten ohne Kundennummer (Frage 2)

Sie erhalten `-2` mit dem Business Key `'NICHT_ANGEMELDET'`. `-1` `'UNBEKANNT'` ist für Kundennummern ohne Stammsatz reserviert; das betrifft 1'495 Bestellungen mit 1'164 Kundennummern. Nicht angemeldet zu sein ist ein gültiger Zustand, eine Kundennummer ohne Stammsatz ein Mangel der Daten, den eine spätere Lieferung beheben kann. In einem gemeinsamen Satz ginge dieser Mangel unter den 27.1 % nicht angemeldeter Events unter.

</details>

## Aufgabe 1.5: Data Contract der eigenen Dimension

<details>
<summary><strong>Tipp 1</strong></summary>

Ein Breaking Change ist eine Änderung, nach der eine bestehende Query eines anderen Teams nicht mehr läuft oder ohne Meldung ein anderes Ergebnis liefert.

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

Prüfen Sie jede Änderung gegen eine Query eines anderen Teams, etwa den Join `ON a.artikel_id = p.artikel_id AND b.bestelltag >= a.gueltig_ab AND b.bestelltag < a.gueltig_bis`. Läuft sie danach noch, und liefert sie dasselbe?

</details>

<details>
<summary><strong>Lösung</strong></summary>

Die vier Data Contracts: [vertraege/dim_kunde.yml](vertraege/dim_kunde.yml), [vertraege/dim_artikel.yml](vertraege/dim_artikel.yml), [vertraege/dim_lager.yml](vertraege/dim_lager.yml), [vertraege/dim_grund.yml](vertraege/dim_grund.yml). `dim_artikel` steht am Ende des Tages in Version 1.1; die Version 1.0 aus Teil 1 ist dieselbe ohne `ist_inferred`.

Beispiele für Änderungen, in Klammern die Version danach:

| Team | Non-breaking Change | Breaking Change |
|---|---|---|
| A | neues Attribut `kundenkarte` (1.1); neuer Wert in `segment` (1.2) | `region` fällt weg (2.0); `kunde_id` wird numerisch (2.0) |
| B | neues Attribut `ist_inferred` (1.1, so geschehen in Sprint 3); neue Kategorie (1.2) | `listenpreis` wird Type 1, der Grain ändert sich (2.0); `kategorie` heisst neu `warengruppe` (2.0) |
| C | neues Attribut `kapazitaet` (1.1); neues Verteilzentrum (1.2) | Koordinaten fallen weg (2.0); `lager_id` wird neu vergeben (2.0) |
| D | neuer Grund G7 (1.1); neues Attribut `ist_kundenseitig` (1.2) | `obergruppe` fällt weg (2.0); Codes werden neu vergeben (2.0) |

Eine Umbenennung ist auch dann ein Breaking Change, wenn der Inhalt gleich bleibt, denn jede Query mit dem alten Namen scheitert. Ein neuer Wert ist ein Non-breaking Change, kann aber eine Query mit fester Werteliste (`WHERE segment IN (...)`) unvollständig machen, ohne dass eine Meldung erscheint. Der Data Contract nennt deshalb den Wertebereich.

</details>

## Aufgabe 1.6: Reihenfolge beim Event Stream

<details>
<summary><strong>Tipp 1</strong></summary>

Ein Stream merkt sich eine Position in der Tabelle, keine Daten. Was sieht er von Zeilen, die vor ihm da waren?

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

Der Stream braucht seine Tabelle, und die Erstlieferung soll im Stream erscheinen. Ein neuer Task ist angehalten, bis ihn jemand startet.

</details>

<details>
<summary><strong>Lösung</strong></summary>

Die Anweisungen laufen in der Reihenfolge C, B, D, E, A.

### Tabelle, Stream, Laden (Frage 1)

Die Tabelle muss vor dem Stream bestehen und der Stream vor dem ersten `COPY`, damit auch die Erstlieferung im Stream erscheint. E darf schon vor D stehen; A kommt zuletzt, damit der Task erst läuft, wenn die Erstlieferung geladen ist.

### B nach D (Frage 2)

Der Stream beginnt dann erst nach den 818'607 Zeilen der Erstlieferung. Der `MERGE` in den Core Layer liest den Stream und übernimmt nur die Nachlieferungen: Nach der ersten enthielte `core.event` höchstens 3'980 statt 822'067 Events, und keine Meldung weist darauf hin.

### A vergessen (Frage 3)

Ein neuer Task ist angehalten. Die Nachlieferung von 10.30 Uhr bleibt in der Landing Zone liegen, Review 1 zeigt in `raw_web.event` weiter 818'607 statt 822'587 Zeilen, und `TASK_HISTORY` enthält keinen Lauf.

</details>
