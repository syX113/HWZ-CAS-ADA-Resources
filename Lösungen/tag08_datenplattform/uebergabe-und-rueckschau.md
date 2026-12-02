# Übergabe und Rückschau

Aufgabe: [tag08_datenplattform/uebergabe-und-rueckschau.md](../../tag08_datenplattform/uebergabe-und-rueckschau.md)

## Aufgabe 7.1: Das Governance-Gate

Tipps und Lösung zur Lücke:
[sql/40_qualitaet/governance_gate.md](sql/40_qualitaet/governance_gate.md).

<details>
<summary><strong>Lösung</strong> zu den Fragen</summary>

### Ergebnis

Mit den Referenzlösungen meldet das Gate keine Zeile: Alle 22 Tabellen und
Views in CORE und MART tragen die fünf Angaben.

Eine Tabelle, die jemand mit `CREATE OR REPLACE TABLE` neu aufgebaut hat,
erscheint mit allen fünf Angaben in `missing_entries`. Das neue Objekt hat
keinen Kommentar; der alte ist mit dem alten Objekt verschwunden. Deshalb
steht `COMMENT ON TABLE` in derselben Datei wie der Aufbau.

Ein Worksheet oder Log genügt nicht, weil es nicht mit dem Objekt
wandert. Wer die Tabelle abfragt, sieht es nicht, und eine Prüfung kann es
nicht lesen. Nach dem nächsten Umbau beschreibt es zudem ein Objekt, das es so
nicht mehr gibt. Den Kommentar dagegen kann das Gate vor jeder Übergabe
automatisch prüfen.

Das Gate prüft nur, ob die Angaben vorhanden sind, nicht ob sie stimmen. Ein
`classification:   /* Lücke 4 */` besteht die Prüfung. Den Inhalt zeigen die
Übersicht in Abschnitt 2 und die Regel für Fact Tables in Abschnitt 3.

</details>

## Aufgabe 7.2: Übergabe an Tag 15

<details>
<summary><strong>Tipp 1</strong>: Denkanstoss</summary>

Schreiben Sie für jemanden, der nur das Repository hat. Jede Zahl, die er nach
einer Datei erwarten soll, gehört in die Tabelle; jede Datei eines anderen
Teams, die vorher laufen muss, unter «Voraussetzungen».

</details>

<details>
<summary><strong>Lösung</strong></summary>

### Ergebnis

Beispiel für Team A; die anderen Teams füllen die Vorlage gleich aus.

#### Team A: Prozess Bestellung

| Angabe | Inhalt |
|---|---|
| Fact Table | `mart.fakt_bestellung` |
| Grain | eine Zeile je Position einer nicht stornierten Bestellung |
| Kennzahlen und Art | `umsatz`, `menge`, additiv |
| eigene Dimension | `mart.dim_kunde`, Data Contract `vertraege/dim_kunde.yml`, Version 1.0 |
| verwendete fremde Dimensionen | `dim_datum`, `dim_kanal` (Plattform), `dim_artikel` (Team B, Version 1.1) |
| Ladeschnitt | 1.1.2026, 00.00 Uhr Europe/Zurich |

#### Dateien in Ausführungsreihenfolge

| Nr. | Datei | erzeugt | Kontrollwert danach |
|---:|---|---|---|
| 1 | `sql/10_raw/team-a_shop_crm.sql` | `raw_shop.bestellung`, `raw_shop.bestellposition`, `raw_crm.kunde` | 58'110, 84'310, 262'878 Zeilen |
| 2 | `sql/20_core/team-a_bestellung_kunde.sql` | `core.bestellung`, `core.bestellposition`, `core.kunde_abzug` | 58'110; 84'310, davon 71'633 gültig; 262'764 |
| 3 | `sql/30_mart/team-a_dim_kunde.sql` | `mart.dim_kunde` | 116'684 Sätze, 94'045 aktuell |
| 4 | `sql/30_mart/team-a_fakt_bestellung.sql` | `mart.fakt_bestellung` | 71'633 Zeilen, Summe `umsatz` 4'299'423.38 |

Voraussetzungen anderer Teams: `sql/00_setup/10_setup_kalender_kanal.sql` vor
Schritt 4; `sql/30_mart/team-b_dim_artikel.sql` vor Schritt 4.

#### Governance

| Objekt | owner | classification | contract_version | freshness_slo |
|---|---|---|---|---|
| `core.bestellung` | Team A | vertraulich | 1.0 | verfügbar bis 03.00 des Folgetags |
| `core.bestellposition` | Team A | vertraulich | 1.0 | verfügbar bis 03.00 des Folgetags |
| `core.kunde_abzug` | Team A | vertraulich | 1.0 | nach jedem Vollabzug, bis 07.00 des Folgetags |
| `mart.dim_kunde` | Team A | vertraulich | 1.0 | verfügbar bis 07.00 des Folgetags nach einem Vollabzug |
| `mart.fakt_bestellung` | Team A | vertraulich | 1.0 | verfügbar bis 07.00 des Folgetags |

#### Bekannte Besonderheiten und Entscheidungen

| Befund | Anzahl | Entscheidung |
|---|---|---|
| leere Tagesdatei 12.2.2025 | 1 Datei, 123 Positionen ohne Bestellung | gekennzeichnet (`hat_bestellung`), nicht in der Fact Table |
| Bestellnummern B99... ohne Bestellung | 18 Positionen | gekennzeichnet, Rückfrage an den Shop |
| Preise mit Dezimalkomma | 12 Positionen | korrigiert und gekennzeichnet (`hatte_komma`), 985.52 CHF |
| Bestellungen ohne Status | 25 | als nicht storniert gezählt |
| Dubletten im CRM | 114 Zeilen in drei Abzügen | verworfen, normale Schreibweise behalten |
| Kundennummern ohne Stammsatz | 1'495 Bestellungen, 1'902 Positionen, 116'831.80 CHF | Platzhalter `-1` |

#### Offene Punkte

- Nachlieferung der Datei vom 12.2.2025 beim Shop anfordern.
- Stammsätze zu 1'164 Kundennummern beim CRM erfragen.
- 902 aktuelle Kunden haben keinen bekannten Ort.

Die Reihenfolge aller Teams steht in
`tag08_datenplattform/sql/00_setup/90_setup_wiederherstellen.sql`.

</details>

## Aufgabe 7.3: Rückschau

<details>
<summary><strong>Lösung</strong></summary>

### Mögliche Lösungen

Die Fragen sind offen. Die Antworten zeigen, wie eine gute Begründung aussehen
kann.

1. Die grösste Wirkung hatte der Beschluss, den Tag in Europe/Zurich
   abzuleiten und den Ladeschnitt auf 00.00 Uhr Schweizer Zeit zu legen
   (Aufgabe 1.3). Er verschiebt 10'053 Ansichten auf einen anderen Tag,
   entscheidet über 342 Events am Jahreswechsel und erklärt den Unterschied
   zwischen 184'342 und 184'460 Zeilen in `fakt_ansicht`. Ebenso gut lassen
   sich die Platzhalter `-1` und `-2` begründen: An `-1` hängen 1'902
   Bestellpositionen und 2'152 Ansichtszeilen, an `-2` 99'571 Ansichtszeilen.
2. Als Erste würde das Team die Vollständigkeit jeder Fact Table gegen den
   Core Layer automatisieren, mit Zeilen und Summe. Diese Prüfung findet
   Fan-out, fehlende Nachträge und doppelte Läufe zugleich. Sie läuft als
   Folgetask des Ladetasks, schreibt ihr Ergebnis in `qualitaet` und
   benachrichtigt den owner.
3. Eine eigene Dimension `dim_besucher` hätte eine Zeile je Besucher, 143'693
   im Geschäftsjahr. Der Platzhalter `-2` würde überflüssig, und Ansichten
   liessen sich nach Merkmalen der Besucher auswerten, ohne den Umweg über
   `dim_kunde`. Dafür kommt eine grosse, vertrauliche Dimension dazu. Die
   Verbindung von Besucher und Kunde ändert sich mit jeder Anmeldung und
   müsste selbst historisiert werden.
4. Bei zehnmal mehr Events wird zuerst der Ladelauf von `fakt_ansicht` zu
   langsam. Er zählt bei jedem Lauf alle Events des Jahres neu, obwohl nur
   wenige Tage Nachträge haben. Danach folgt die View `core.event_sitzung`,
   die bei jeder Query alle Events sortiert. Abhilfe schafft, nur die Tage neu
   zu zählen, die der Stream betrifft, und die Sessions als Tabelle zu führen.

### Leitfragen für die Besprechung

- Welche Zahl des Tages hätte sich ohne den Beschluss geändert, den Ihr Team
  genannt hat?
- Wer erfährt es, wenn die automatische Prüfung anschlägt, und wer
  entscheidet dann?
- Welche Frage von Tag 15 liesse sich mit einer Dimension für Besucher
  beantworten, die heute offen bleibt?

</details>
