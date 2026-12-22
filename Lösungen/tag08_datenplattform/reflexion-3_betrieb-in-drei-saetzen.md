# Reflexion 3: Betrieb in drei Sätzen

Aufgabe: [tag08_datenplattform/reflexion-3_betrieb-in-drei-saetzen.md](../../tag08_datenplattform/reflexion-3_betrieb-in-drei-saetzen.md)

<details>
<summary><strong>Tipp 1</strong></summary>

Satz 1 braucht eine Zahl, die man erwarten würde, wenn alles stimmt: einen Kontrollwert, eine Spanne aus den Daten oder eine Zusage aus `freshness_slo`.

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

Für Satz 3 lesen Sie den Kommentar des Objekts: `owner` nennt, wer entscheidet. Wen Sie informieren, sehen Sie an den Objekten, die das gemeldete Objekt in `source_lineage` aufführen.

</details>

<details>
<summary><strong>Lösung</strong></summary>

| Nr. | Objekt | Ursache | Beleg |
|---:|---|---|---|
| 1 | `fakt_retoure` | Quelle | G7 fehlt in der Codeliste und in `dim_grund` |
| 2 | `fakt_lagerbestand` | Nutzung | 24'827'111 geteilt durch 357 Tage ergibt 69'543.73 |
| 3 | `fakt_bestellung` | Quelle | 0 Bestellungen an einem Tag, sonst 83 bis 304 |
| 4 | `fakt_ansicht` | Plattform | Task angehalten, letzte Ladung am Ende von Tag 8 |

Die Sätze unten sind Beispiele, jede Meldung lässt sich anders formulieren. Entscheiden darf der Owner, auch wenn ein anderes Team den Fehler gefunden hat.

### Meldung 1: `fakt_retoure`

1. Die Ursache liegt in der Quelle: Das Retourenportal verwendet den Code G7, den die Codeliste nicht kennt, und die Kontrolle `returns_without_reason` aus der Datei von Team D zeigt diese Retouren jetzt an, erwartet ist 0.
2. Team D fordert die Codeliste mit Bezeichnung und Obergruppe von G7 an, lädt `dim_grund` und danach `fakt_retoure`; bis dahin bleiben die Retouren bei `-1`, und niemand ordnet G7 einem ähnlichen Grund zu oder ändert die Codeliste in der Landing Zone von Hand.
3. Team D entscheidet und bittet das Retourenportal, neue Codes künftig vorher zu melden; informiert werden alle, die nach Grund auswerten, weil ihre Berichte bis zur Korrektur einen Anteil «unbekannt» zeigen.

Der Platzhalter hält die Retouren in jeder Summe, bis ihr Grund bekannt ist. Zur Grössenordnung: Je Grund kommen 1'350 bis 1'446 Retouren im Jahr, rund 4 am Tag. Für die Nutzer von `dim_grund` ist ein neuer Grund laut Data Contract ein Non-breaking Change, also Version 1.1, wie in der Lösung zu Aufgabe 1.5.

### Meldung 2: `fakt_lagerbestand`

1. Die Daten stimmen, der Fehler liegt in der Nutzung: Das Dashboard summiert einen semi-additiven Bestand über 357 Tage, und 24'827'111 geteilt durch 357 ergibt den Jahresdurchschnitt von 69'543.73 Stück.
2. Das Dashboard zeigt künftig je Zeitraum den Bestand am letzten Tag oder den Durchschnitt über die Tage; an der Fact Table ändert niemand etwas.
3. Wer das Dashboard betreibt, korrigiert es, Team C erklärt als Owner die Kennzahl, und informiert wird die Lagerleitung.

Am Stichtag 31.12.2025 lagen 79'024 Stück an Lager, das passt zur Erwartung der Lagerleitung. Team C kann zusätzlich eine View mit dem Bestand je Monatsende anbieten.

### Meldung 3: `fakt_bestellung`

1. Die Ursache liegt in der Quelle: Das Shop-Backend hat eine leere Bestelldatei geliefert, `raw_shop.bestellung` hat für gestern keine Zeile, und 2025 waren es an jedem Tag mit Lieferung 83 bis 304 Bestellungen.
2. Team A fordert die Datei beim Shop neu an und lädt sie nach; bis dahin löscht niemand die Positionen, schätzt den Tag oder kopiert einen anderen Tag hinein.
3. Team A entscheidet als Owner von `core.bestellung` und `fakt_bestellung`; informiert werden die Nutzer der Auswertung Umsatz je Ansicht, weil der Umsatz dieses Tages fehlt und die Zusage «verfügbar bis 07.00 des Folgetags» verletzt ist.

Dass Kunden bestellt haben, zeigen die 124 Positionen des Tages. Sie stehen in `core.bestellposition` mit `hat_bestellung = FALSE`.

### Meldung 4: `fakt_ansicht`

1. Die Ursache liegt in der Plattform: Der Task `raw_web.t_laden` ist angehalten, `SHOW TASKS IN SCHEMA raw_web` zeigt `suspended`, und `MAX(geladen_am)` in `raw_web.event` steht auf Tag 8, zugesagt sind «neue Dateien innert 10 Minuten geladen».
2. Team B prüft mit `SHOW STREAMS`, ob der Stream noch gültig ist (Spalte `stale`), startet den Task mit `ALTER TASK raw_web.t_laden RESUME` und führt den Core Layer und `fakt_ansicht` nach; es lädt nicht mit `FORCE = TRUE` und legt die Raw-Tabelle nicht neu an.
3. Team B entscheidet als Owner von `raw_web.event`, `core.event` und `fakt_ansicht`; informiert werden die Nutzer von `fakt_ansicht`, weil die Ansichten seit Tag 8 fehlen und sich beim Nachtragen auch die Zahlen vergangener Monate ändern.

Die Load-Metadaten sorgen dafür, dass der Task nur die neuen Dateien lädt. `FORCE = TRUE` übergeht sie und lädt alles ein zweites Mal; eine neue Tabelle hätte keine mehr, und damit fehlte auch der Beleg, wann was geladen wurde.

### Meldung 4 nach drei Monaten

Liegt eine Datei länger als 64 Tage in der Landing Zone und wurde auch die Tabelle vor mehr als 64 Tagen zum ersten Mal geladen, kann `COPY` laut Snowflake-Dokumentation nicht mehr feststellen, ob die Datei schon geladen ist, und überspringt sie ohne Fehlermeldung. Dann nennt Team B die fehlenden Dateien gezielt (`FILES` oder `PATTERN`) und lädt sie mit `LOAD_UNCERTAIN_FILES = TRUE`; Wiederholungen fängt der `MERGE` auf `event_id` im Core Layer ab.

Nach mehreren Wochen kann auch der Stream ungültig sein. Dann legt Team B ihn vor dem ersten Ladelauf neu an und führt den Core Layer einmal aus der ganzen Raw-Tabelle nach. Auch das ist wegen des `MERGE` auf `event_id` wiederholbar.

### Fürs Plenum

Nach den beiden Vorträgen und der Rückmeldung der Teams, denen die Objekte gehören:

1. Welches «nicht» aus Satz 2 schützt den Raw Layer oder die Historie?
2. Was ändert sich bei Meldung 4, wenn der Task erst nach drei Monaten wieder läuft?
3. Welche Angabe im Übergabe-README hätte die Suche nach dem Owner erspart?

Zu Frage 3: Die Governance-Tabelle nennt den Owner jedes Objekts, und unter «Voraussetzungen anderer Teams» steht, wer von wem abhängt. Unter «Offene Punkte» gehört der Hinweis, dass der Task seit Tag 8 angehalten ist und wie er wieder startet.

</details>
