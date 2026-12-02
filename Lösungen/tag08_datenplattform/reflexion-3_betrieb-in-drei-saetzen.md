# Reflexion 3: Betrieb in drei Sätzen

Aufgabe: [tag08_datenplattform/reflexion-3_betrieb-in-drei-saetzen.md](../../tag08_datenplattform/reflexion-3_betrieb-in-drei-saetzen.md)

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Satz 1 braucht eine Zahl, die man erwarten würde, wenn alles stimmt: einen
Kontrollwert, eine Spanne aus den Daten oder eine Zusage aus `freshness_slo`.
«Die Daten prüfen» ist keine Prüfung.

</details>

<details>
<summary><strong>Tipp 2</strong>: konkreter Hinweis</summary>

Für Satz 3 lesen Sie den Kommentar des Objekts: `owner` nennt, wer entscheidet.
Wer informiert werden muss, steht nicht im eigenen Kommentar, sondern in
`source_lineage` der Objekte, die darauf aufbauen.

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Ergebnis

| Nr. | Objekt | Ursache | Beleg |
|---:|---|---|---|
| 1 | `fakt_retoure` | Quelle | G7 fehlt in der Codeliste und in `dim_grund` |
| 2 | `fakt_lagerbestand` | Nutzung | 24'827'111 geteilt durch 357 Tage ergibt 69'543.73 |
| 3 | `fakt_bestellung` | Quelle | 0 Bestellungen an einem Tag, sonst 83 bis 304 |
| 4 | `fakt_ansicht` | Plattform | Task angehalten, letzte Ladung am Ende von Tag 8 |

### Mögliche Lösungen

Die Antworten sind Beispiele. Jede Meldung lässt sich anders formulieren;
was eine gute Antwort ausmacht, steht unter den Kriterien.

#### Meldung 1: `fakt_retoure`, Ursache in der Quelle

1. Das Retourenportal verwendet einen Code, den die Codeliste nicht kennt:
   `fakt_retoure` hatte bisher keine Zeile mit `grund_sid` `-1`, je Grund
   kommen 1'350 bis 1'446 Retouren im Jahr, rund 4 am Tag, und die Kontrolle
   `returns_without_reason` aus der Datei von Team D zeigt jetzt die Retouren
   mit G7 statt 0.
2. Team D fordert die Codeliste mit Bezeichnung und Obergruppe von G7 an, lädt
   `dim_grund` und baut `fakt_retoure` neu auf; bis dahin bleiben die Retouren
   bei `-1` und zählen in jeder Summe mit, und niemand schlägt G7 einem
   ähnlichen Grund zu, filtert die Retouren heraus oder ändert die Codeliste in
   der Landing Zone von Hand.
3. Team D entscheidet und bittet das Retourenportal, neue Codes künftig vorher
   zu melden; informiert werden die Nutzer von `fakt_retoure`, weil
   Auswertungen nach Grund bis zur Korrektur einen Anteil «unbekannt» zeigen.

Für die Nutzer von `dim_grund` ist ein neuer Grund laut Data Contract ein
Non-breaking Change, also Version 1.1, wie in der Lösung zu Aufgabe 1.5.

#### Meldung 2: `fakt_lagerbestand`, Ursache in der Nutzung

1. Die Daten stimmen; das Dashboard summiert einen semi-additiven Bestand über
   357 Tage: 24'827'111 geteilt durch 357 ergibt den Durchschnitt 69'543.73,
   und am Stichtag 31.12.2025 liegen 79'024 Stück an Lager.
2. Das Dashboard zeigt je Zeitraum den Bestand am letzten Tag oder den
   Durchschnitt über die Tage; die Fact Table bleibt, wie sie ist.
3. Wer das Dashboard betreibt, korrigiert es; Team C erklärt als owner die
   Kennzahl und kann eine View mit dem Bestand je Monatsende anbieten;
   informiert wird die Lagerleitung.

#### Meldung 3: `fakt_bestellung`, Ursache in der Quelle

1. Das Shop-Backend hat eine leere Bestelldatei geliefert: `raw_shop.bestellung`
   hat für diesen Tag keine Zeile, an jedem anderen Tag 2025 waren es 83 bis
   304 Bestellungen, im Mittel 160, und alle 124 Positionen des Tages stehen in
   `core.bestellposition` mit `hat_bestellung = FALSE`.
2. Team A fordert die Datei beim Shop neu an und lädt sie nach; niemand löscht
   die Positionen, schätzt den Tag oder kopiert einen anderen Tag hinein.
3. Team A entscheidet als owner von `core.bestellung` und `fakt_bestellung`;
   informiert werden die Nutzer der Auswertung Umsatz je Ansicht, weil der
   Umsatz dieses Tages fehlt und die Zusage «verfügbar bis 07.00 des
   Folgetags» verletzt ist.

#### Meldung 4: `fakt_ansicht`, Ursache in der Plattform

1. Der Task `raw_web.t_laden` ist seit dem Ende von Tag 8 angehalten:
   `SHOW TASKS IN SCHEMA raw_web` zeigt `suspended`, `MAX(geladen_am)` in
   `raw_web.event` steht auf Tag 8, zugesagt sind «neue Dateien innert 10
   Minuten geladen».
2. Team B prüft, ob der Stream noch gültig ist (`SHOW STREAMS`, Spalte
   `stale`), startet den Task mit `ALTER TASK raw_web.t_laden RESUME` und führt
   den Core Layer und `fakt_ansicht` nach; nicht `FORCE = TRUE` und die
   Raw-Tabelle nicht neu anlegen, denn die Load-Metadaten verhindern doppeltes
   Laden, und eine neue Tabelle verlöre den Beleg.
3. Team B entscheidet als owner von `raw_web.event`, `core.event` und
   `fakt_ansicht`; informiert werden die Nutzer von `fakt_ansicht`, weil die
   Ansichten seit Tag 8 fehlen und sich beim Nachtragen auch die Zahlen
   vergangener Monate ändern.

### Kriterien einer guten Antwort

- Satz 1 ordnet die Ursache einer Stelle zu und belegt sie mit einer Prüfung,
  die jemand ausführen kann, und einer erwarteten Zahl.
- Satz 2 enthält ein «nicht», das Beleg und Historie schützt: kein
  `FORCE = TRUE`, kein `CREATE OR REPLACE` auf RAW, kein Löschen, keine
  Handarbeit in der Landing Zone.
- Satz 3 nennt Rollen aus dem Kommentar und die Nutzer, keine Personen.
- Die drei Sätze passen zusammen: Wer die Ursache in der Quelle sieht,
  repariert nicht in der Plattform.

### Typische Denkfehler

- Viele gehen davon aus, dass behebt, wer den Fehler findet. Entscheiden darf
  aber der owner; die anderen melden und informieren.
- Eine leere Datei heisst nicht, dass es keinen Umsatz gab. Ein Tag ohne
  Bestellung ist bei 83 bis 304 Bestellungen je Tag nicht plausibel.
- Neu laden mit `FORCE = TRUE` wirkt sicher, lädt aber alles ein zweites Mal,
  was schon da ist.
- Eine falsche Zahl im Dashboard heisst nicht, dass die Daten falsch sind.
  Meldung 2 ist ein Fehler der Nutzung.
- Der Platzhalter `-1` ist nicht der Fehler. Er hält die Retouren in jeder
  Summe, bis ihr Grund bekannt ist.

### Leitfragen für die Besprechung

Zwei Teams lesen vor, und das Team des owners ergänzt oder widerspricht.

1. Welche Meldung hat ihre Ursache in der Quelle, welche in der Plattform,
   welche in der Nutzung, und welche Zahl hat es gezeigt?
2. Welches «nicht» aus Satz 2 schützt den Raw Layer oder die Historie?
3. Was ändert sich bei Meldung 4, wenn der Task erst nach drei Monaten wieder
   läuft?
4. Welche Angabe im Übergabe-README hätte die Suche nach dem owner erspart?

Zu Frage 3: Liegt eine Datei länger als 64 Tage in der Landing Zone und wurde
auch die Tabelle vor mehr als 64 Tagen zum ersten Mal geladen, kann `COPY` laut
Snowflake-Dokumentation nicht mehr feststellen, ob die Datei schon geladen ist,
und überspringt sie ohne Fehlermeldung. Dann nennt Team B die fehlenden Dateien
gezielt (`FILES` oder `PATTERN`) und lädt sie mit
`LOAD_UNCERTAIN_FILES = TRUE`; Wiederholungen fängt der `MERGE` auf `event_id`
im Core Layer ab. Nach mehreren Wochen kann auch der Stream ungültig sein. Dann
legt Team B ihn vor dem ersten Ladelauf neu an und führt den Core Layer einmal
aus der ganzen Raw-Tabelle nach; auch das ist wegen des `MERGE` auf `event_id`
wiederholbar.

Zu Frage 4: Die Governance-Tabelle nennt den owner jedes Objekts; unter
«Voraussetzungen anderer Teams» steht, wer von wem abhängt; unter «Offene
Punkte» steht, dass der Task seit Tag 8 angehalten ist und wie er wieder
startet.

</details>
