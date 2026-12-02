# Teil 1: Auftrag und Abstimmung

Aufgabe: [tag08_datenplattform/teil-1_auftrag-und-abstimmung.md](../../tag08_datenplattform/teil-1_auftrag-und-abstimmung.md)

## Aufgabe 1.1: Bus Matrix

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Gehen Sie je Fact Table vom Grain aus: Welche Fragen soll eine Zeile
beantworten können (wann, was, wer, über welchen Weg, wo, warum)? Jede
dieser Fragen ist eine Dimension.

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

Eine Retoure hat einen Tag, einen Artikel, einen Kunden, einen Grund und ein
Lager. Ein Tagesbestand hat keinen Kunden und keinen Kanal. Zählen Sie bei der
Abhängigkeit nur die Dimensionen, die ein anderes Team oder das Plattform-Team
baut.

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Ergebnis

| Prozess (Team) | Fact Table | Grain | Kennzahlen und Art | `dim_datum` | `dim_artikel` | `dim_kunde` | `dim_kanal` | `dim_lager` | `dim_grund` | Summe |
|---|---|---|---|---|---|---|---|---|---|---:|
| Bestellung (A) | `fakt_bestellung` | eine Zeile je Bestellposition | `umsatz`, `menge`: additiv | x | x | x | x | | | 4 |
| Produktansicht (B) | `fakt_ansicht` | eine Zeile je Tag, Besucher, Artikel und Kanal | `ansichten`: additiv | x | x | x | x | | | 4 |
| Lagerbestand (C) | `fakt_lagerbestand` | eine Zeile je Tag, Artikel und Lager | `bestand`: semi-additiv | x | x | | | x | | 3 |
| Retoure (D) | `fakt_retoure` | eine Zeile je Retoure | `retourwert`, `menge`: additiv | x | x | x | | x | x | 5 |
| **Summe** | | | | 4 | 4 | 3 | 2 | 2 | 1 | 16 |
| **erstellt von** | | | | Plattform | B | A | Plattform | C | D | |

Fremde Dimensionen je Team (Zeilensumme ohne die eigene): A 3, B 3, C 2, D 4.

### Begründung

2. Die meiste Abstimmung verlangt `dim_artikel`. Alle vier Fact Tables
   verwenden sie, sie ist historisiert, und Team B baut sie erst in Sprint 2b.
   `dim_datum` hat dieselbe Spaltensumme, steht aber schon vor Sprint 1
   bereit.
3. Am stärksten abhängig ist Team D. Vier der fünf Dimensionen von
   `fakt_retoure` stammen von Team A, B, C und dem Plattform-Team.
4. Abgestimmt wird nach der Spaltensumme, zuerst `dim_artikel` und
   `dim_datum`, dann `dim_kunde`, danach `dim_kanal` und `dim_lager`.
   `dim_grund` verwendet nur Team D, es entscheidet allein.

Für die Frage der Leitung E-Commerce teilen `fakt_bestellung` und
`fakt_ansicht` die Dimensionen `dim_datum`, `dim_artikel`, `dim_kunde` und
`dim_kanal`. Die Auswertung in Sprint 4 braucht davon `dim_datum` und
`dim_artikel`.

### Typische Denkfehler

- Manche lassen `dim_kunde` bei `fakt_ansicht` weg, weil viele Besucher nicht
  angemeldet sind. Die angemeldeten tragen aber eine `kunde_id`, und die
  anderen erhalten den Platzhalter `-2` (Aufgabe 1.4).
- Oft wird `dim_kanal` bei `fakt_retoure` angekreuzt. Die Retoure führt aber
  keinen Kanal; er liesse sich nur über die Bestellung ableiten.

</details>

## Aufgabe 1.2: Beschlüsse zur eigenen Dimension

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Zwei Fragen je Spalte: Braucht eine Auswertung sie? Und wenn sich der Wert
ändert, soll eine Kennzahl der Vergangenheit beim alten oder beim neuen Wert
stehen?

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

Type 2 lohnt sich nur für Attribute, deren Änderung eine echte Änderung ist
und nach denen ausgewertet wird. Ein Wert, der in einem Abzug fehlt und im
nächsten wieder derselbe ist, hat sich nicht geändert. Spalten mit
Personenbezug, die keine Auswertung braucht, bleiben in CORE.

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Ergebnis

#### Team A, `dim_kunde`

| Spalte | aufnehmen | Type | Begründung |
|---|---|---|---|
| `kunde_id` | ja | Business Key | verbindet Abzüge, Bestellungen, Events und Retouren |
| `name`, `email` | nein | | keine Auswertung braucht sie; ohne sie bleibt die Dimension weniger heikel |
| `alter` | ja, als `alter_jahre` | 1 | `ALTER` ist ein reserviertes Wort |
| `geschlecht` | ja | 1 | Auswertungsmerkmal, Stand des letzten Abzugs |
| `ort` | ja | 1 | letzter bekannter Wert; ein fehlender Ort ist kein Umzug (Aufgabe 4.2) |
| `plz` | nein | | Ort und Region genügen; die Postleitzahl macht Personen leichter wiedererkennbar |
| `region`, `land` | ja | 1 | `land` vereinheitlicht: 16 Schreibweisen, 14 Länder |
| `akquisitionskanal` | ja | 1 | ändert sich fachlich nicht |
| `segment` | ja | 2 | 22'639 Wechsel zwischen den Abzügen; ein Umsatz soll beim Segment stehen, das am Bestelltag galt |
| `erfasst_am` | ja | 1 | Beginn der ersten Version |

#### Team B, `dim_artikel`

| Spalte | aufnehmen | Type | Begründung |
|---|---|---|---|
| `artikel_id` | ja | Business Key | Format A und fünf Ziffern |
| `bezeichnung`, `marke`, `kategorie`, `abteilung` | ja | 1 | eine Korrektur gilt rückwirkend; 60 Artikel ohne Kategorie |
| `listenpreis` | ja | 2 | 16'014 Artikel haben mehr als einen Preisstand; eine Ansicht soll den Preis ihres Tages tragen |
| `einstandspreis` | nein | | Einkaufskonditionen; die Spalte höbe die Einstufung der ganzen Dimension |
| `sku` | nein | | zweite Nummer für die Logistik |
| `lager_id` | nein | | gehört zum Prozess Lagerbestand |

#### Team C, `dim_lager`

`lager_id` als Business Key, `bezeichnung`,
`breitengrad`, `laengengrad` je Type 1. Ein Verteilzentrum zieht nicht um; eine
neue Bezeichnung ersetzt die alte.

#### Team D, `dim_grund`

`grund_id` als Business Key, `bezeichnung` und
`obergruppe` je Type 1. Ein umformulierter Grund meint dasselbe.

Datum von `fakt_retoure`: der Retourentag `retourdatum`, wie im ersten
Entwurf der Kurzübung «Retourenquote je Monat» an Tag 7. Mit ihm plant die
Logistik das Retourenlager, und auf ihm gilt der Ladeschnitt: 8'357 der
8'581 Retouren liegen im Geschäftsjahr. Vertretbar wäre zusätzlich der
Bestelltag, `dim_datum` in zwei Rollen; das Modell des Tages führt ihn nicht.
Die Retourenquote steht nicht als Spalte in `fakt_retoure`; sie entsteht in
einer Query über `fakt_retoure` und `fakt_bestellung`.

### Typische Denkfehler

- Manche Teams setzen Type 2 auf jedes Attribut, damit nichts verloren geht.
  Jede Version vervielfacht aber die Zeilen und verlangt den Zeitraum im Join
  jeder Fact Table.
- Type 2 für `ort` bringt nichts. Die Daten enthalten keinen einzigen Wechsel
  zwischen zwei bekannten Orten, nur Lücken (Aufgabe 4.2).

</details>

## Aufgabe 1.3: Ein Vorgang, zwei Kalendertage

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Am 1. März gilt in Zürich noch Winterzeit, UTC plus eine Stunde. Rechnen Sie
den UTC-Timestamp in Schweizer Zeit um.

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Ergebnis

Die Ansicht um `2025-02-28T23:40:00Z` war in Zürich am 1. März um 00.40 Uhr.
Schneidet Team B das Datum aus dem UTC-Timestamp ab, fällt die Ansicht auf
den 28. Februar; die Bestellung fällt auf den 1. März. Der Februar zeigt dann
eine Ansicht ohne Umsatz, der März einen Umsatz ohne Ansicht. Der Quotient ist
in beiden Monaten verzerrt.

Die Schätzung «Tausende» ist richtig. 4'760 der 58'110 Bestellungen (8.2 %)
liegen zwischen Mitternacht und 01.00 Uhr (Winter) oder 02.00 Uhr (Sommer)
Lokalzeit und fielen in UTC auf den Vortag. Bei den Ansichten trifft es
10'053.

Die Plattform hält Timestamps in UTC und leitet den Tag in Europe/Zurich ab,
für alle Teams gleich:
`TO_DATE(CONVERT_TIMEZONE('UTC', 'Europe/Zurich', zeitpunkt_utc))`. Das
Shop-Backend liefert schon Lokalzeit; dort ist der Tag das Datum von
`bestelldatum`.

### Typische Denkfehler

- Viele erwarten nur ein paar Fälle um Mitternacht. Ein Onlineshop verkauft
  aber auch nachts, und rund jede zwölfte Bestellung ist betroffen.

</details>

## Aufgabe 1.4: Gemeinsame Werte

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Was soll eine Auswertung nach Kanal zeigen, und was soll erhalten bleiben,
wenn später jemand fragt, woher ein Wert stammt?

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Ergebnis

1. **Zwei Sätze mit derselben Bezeichnung.** `dim_kanal` führt je Rohwert einen
   Satz (`Search` und `Adwords`), beide mit `bezeichnung` «Bezahlte Suche».
   Der Join bleibt einfach (`kanal_id = kanal`), die Herkunft bleibt sichtbar,
   und ausgewertet wird nach `bezeichnung`. `dim_kanal` hat damit 8 Sätze:
   7 Kanäle und den Platzhalter, mit 6 verschiedenen Bezeichnungen ohne den
   Platzhalter.
2. **Nicht denselben Satz.** Eine Ansicht ohne `kunde_id` erhält `-2` «nicht
   angemeldet», Business Key `'NICHT_ANGEMELDET'`. `-1` `'UNBEKANNT'` bleibt
   für Kundennummern ohne Stammsatz (1'495 Bestellungen mit 1'164
   Kundennummern). `-2` beschreibt einen
   gültigen Zustand, `-1` einen Mangel der Daten, der sich mit einer späteren
   Lieferung beheben lässt. In einem Satz vermischt, ginge der Mangel in den
   27.1 % nicht angemeldeter Events unter.

### Typische Denkfehler

- Manche benennen Search in Adwords um. Dann zeigt die Fact Table einen Wert,
  den das Shop-Backend nie geliefert hat, und der Abgleich mit der Quelle
  scheitert.

</details>

## Aufgabe 1.5: Data Contract der eigenen Dimension

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Ein Breaking Change ist eine Änderung, nach der eine bestehende Query eines anderen
Teams nicht mehr läuft oder still ein anderes Ergebnis liefert.

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

Prüfen Sie jede Änderung gegen eine Query eines anderen Teams, etwa den
Join `ON a.artikel_id = p.artikel_id AND b.bestelltag >= a.gueltig_ab AND
b.bestelltag < a.gueltig_bis`. Läuft sie danach noch, und liefert sie
dasselbe?

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Ergebnis

Die vier Data Contracts: [vertraege/dim_kunde.yml](vertraege/dim_kunde.yml),
[vertraege/dim_artikel.yml](vertraege/dim_artikel.yml),
[vertraege/dim_lager.yml](vertraege/dim_lager.yml),
[vertraege/dim_grund.yml](vertraege/dim_grund.yml). `dim_artikel` steht am
Ende des Tages in Version 1.1; die Version 1.0 aus Teil 1 ist dieselbe ohne
`ist_inferred`.

| Team | Non-breaking Change | Breaking Change |
|---|---|---|
| A | neues Attribut `kundenkarte` (1.1); neuer Wert in `segment` (1.2) | `region` fällt weg (2.0); `kunde_id` wird numerisch (2.0) |
| B | neues Attribut `ist_inferred` (1.1, so geschehen in Sprint 3); neue Kategorie (1.2) | `listenpreis` wird Type 1, der Grain ändert sich (2.0); `kategorie` heisst neu `warengruppe` (2.0) |
| C | neues Attribut `kapazitaet` (1.1); neues Verteilzentrum (1.2) | Koordinaten fallen weg (2.0); `lager_id` wird neu vergeben (2.0) |
| D | neuer Grund G7 (1.1); neues Attribut `ist_kundenseitig` (1.2) | `obergruppe` fällt weg (2.0); Codes werden neu vergeben (2.0) |

### Begründung

Eine Umbenennung ist ein Breaking Change, auch wenn der Inhalt gleich bleibt: Jede
Query mit dem alten Namen scheitert. Ein neuer Wert ist ein Non-breaking Change, kann
aber eine Query mit fester Werteliste (`WHERE segment IN (...)`) stillschweigend
unvollständig machen; der Data Contract nennt deshalb den Wertebereich.

</details>

## Aufgabe 1.6: Reihenfolge beim Event Stream

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Ein Stream merkt sich eine Position in der Tabelle, keine Daten. Was sieht
er von Zeilen, die vor ihm da waren?

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Ergebnis

Reihenfolge: **C, B, D, E, A**. Die Tabelle muss vor dem Stream bestehen, der
Stream vor dem ersten `COPY`, damit schon die Erstlieferung im Stream
erscheint. E darf auch vor D stehen; entscheidend ist, dass A zuletzt kommt.

### Begründung

- **B nach D:** Der Stream beginnt nach den 818'607 Zeilen der Erstlieferung.
  Der `MERGE` in den Core Layer liest den Stream und übernimmt nur die
  Nachlieferungen. `core.event` enthält dann einige tausend statt rund 820'000
  Events, ohne Fehlermeldung.
- **A vergessen:** Ein neuer Task ist angehalten. Die Nachlieferung von
  10.30 Uhr bleibt in der Landing Zone liegen; Review 1 zeigt in
  `raw_web.event` weiter 818'607 statt 822'587 Zeilen, und `TASK_HISTORY`
  ist leer.

</details>
