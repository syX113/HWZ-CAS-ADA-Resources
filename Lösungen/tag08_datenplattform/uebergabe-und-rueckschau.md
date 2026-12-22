# Übergabe und Rückschau

Aufgabe: [tag08_datenplattform/uebergabe-und-rueckschau.md](../../tag08_datenplattform/uebergabe-und-rueckschau.md)

## Aufgabe 7.1: Das Governance-Gate

Tipps und Lösung zur Lücke: [sql/40_qualitaet/governance_gate.md](sql/40_qualitaet/governance_gate.md). Hier geht es um die Fragen.

<details>
<summary><strong>Tipp 1</strong></summary>

Zu Frage 2: Woran hängt ein Kommentar, am Namen der Tabelle oder am Objekt selbst?

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

Zu Frage 3: Jemand baut die Tabelle in drei Monaten um. Wer bemerkt, dass die Angaben im Worksheet nicht mehr stimmen, und wer bemerkt es beim Kommentar?

</details>

<details>
<summary><strong>Lösung</strong></summary>

Mit den Referenzlösungen meldet das Gate keine Zeile: Alle 22 Tabellen und Views in CORE und MART tragen die fünf Angaben.

### Nach einem Neuaufbau (Frage 2)

Die Tabelle erscheint mit allen fünf Angaben in `missing_entries`. `CREATE OR REPLACE TABLE` legt ein neues Objekt ohne Kommentar an, der alte ist mit dem alten Objekt verschwunden. Deshalb steht `COMMENT ON TABLE` in derselben Datei wie der Aufbau.

### Worksheet oder Log (Frage 3)

Ein Worksheet wandert nicht mit dem Objekt. Wer die Tabelle abfragt, sieht es nicht, und nach dem nächsten Umbau beschreibt es ein Objekt, das es so nicht mehr gibt. Den Kommentar kann das Gate vor jeder Übergabe automatisch prüfen.

Geprüft wird dabei nur, ob die Angaben vorhanden sind. Ob sie stimmen, erkennt das Gate nicht; auch ein `classification:   /* Lücke 4 */` besteht die Prüfung. Den Inhalt zeigen die Übersicht in Abschnitt 2 und die Regel für Fact Tables in Abschnitt 3.

</details>

## Aufgabe 7.2: Übergabe an Tag 15

<details>
<summary><strong>Tipp 1</strong></summary>

Schreiben Sie für jemanden, der nur das Repository hat. Jede Zahl, die diese Person nach einer Datei erwarten soll, gehört in die Tabelle; jede Datei eines anderen Teams, die vorher laufen muss, unter «Voraussetzungen».

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

Die Kontrollwerte stehen im Kopf jeder SQL-Datei, die fünf Angaben im Kommentar des Objekts. Welche fremden Tabellen Ihre Dateien brauchen, sehen Sie an `FROM` und `JOIN`.

</details>

<details>
<summary><strong>Lösung</strong></summary>

So sieht die Vorlage für Team A aus; die anderen Teams füllen sie gleich aus. Die Reihenfolge aller Teams steht in `tag08_datenplattform/sql/00_setup/90_setup_wiederherstellen.sql`.

### Team A, Prozess Bestellung

| Angabe | Inhalt |
|---|---|
| Fact Table | `mart.fakt_bestellung` |
| Grain | eine Zeile je Position einer nicht stornierten Bestellung |
| Kennzahlen und Art | `umsatz`, `menge`, additiv |
| eigene Dimension | `mart.dim_kunde`, Data Contract `vertraege/dim_kunde.yml`, Version 1.0 |
| verwendete fremde Dimensionen | `dim_datum`, `dim_kanal` (Plattform), `dim_artikel` (Team B, Version 1.1) |
| Ladeschnitt | 1.1.2026, 00.00 Uhr Europe/Zurich |

### Dateien in Ausführungsreihenfolge

| Nr. | Datei | erzeugt | Kontrollwert danach |
|---:|---|---|---|
| 1 | `sql/10_raw/team-a_shop_crm.sql` | `raw_shop.bestellung`, `raw_shop.bestellposition`, `raw_crm.kunde` | 58'110, 84'310, 262'878 Zeilen |
| 2 | `sql/20_core/team-a_bestellung_kunde.sql` | `core.bestellung`, `core.bestellposition`, `core.kunde_abzug` | 58'110; 84'310, davon 71'633 gültig; 262'764 |
| 3 | `sql/30_mart/team-a_dim_kunde.sql` | `mart.dim_kunde` | 116'684 Sätze, 94'045 aktuell |
| 4 | `sql/30_mart/team-a_fakt_bestellung.sql` | `mart.fakt_bestellung` | 71'633 Zeilen, Summe `umsatz` 4'299'423.38 |

Voraussetzungen anderer Teams: `sql/00_setup/10_setup_kalender_kanal.sql` vor Schritt 4; `sql/30_mart/team-b_dim_artikel.sql` vor Schritt 4.

### Governance

| Objekt | owner | classification | contract_version | freshness_slo |
|---|---|---|---|---|
| `core.bestellung` | Team A | vertraulich | 1.0 | verfügbar bis 03.00 des Folgetags |
| `core.bestellposition` | Team A | vertraulich | 1.0 | verfügbar bis 03.00 des Folgetags |
| `core.kunde_abzug` | Team A | vertraulich | 1.0 | nach jedem Vollabzug, bis 07.00 des Folgetags |
| `mart.dim_kunde` | Team A | vertraulich | 1.0 | verfügbar bis 07.00 des Folgetags nach einem Vollabzug |
| `mart.fakt_bestellung` | Team A | vertraulich | 1.0 | verfügbar bis 07.00 des Folgetags |

### Bekannte Besonderheiten und Entscheidungen

| Befund | Anzahl | Entscheidung |
|---|---|---|
| leere Tagesdatei 12.2.2025 | 1 Datei, 123 Positionen ohne Bestellung | gekennzeichnet (`hat_bestellung`), nicht in der Fact Table |
| Bestellnummern B99... ohne Bestellung | 18 Positionen | gekennzeichnet, Rückfrage an den Shop |
| Preise mit Dezimalkomma | 12 Positionen | korrigiert und gekennzeichnet (`hatte_komma`), 985.52 CHF |
| Bestellungen ohne Status | 25 | als nicht storniert gezählt |
| Dubletten im CRM | 114 Zeilen in drei Abzügen | verworfen, normale Schreibweise behalten |
| Kundennummern ohne Stammsatz | 1'495 Bestellungen, davon 1'296 nicht storniert mit 1'902 Positionen und 116'831.80 CHF | Platzhalter `-1` |

### Offene Punkte

- Nachlieferung der Datei vom 12.2.2025 beim Shop anfordern.
- Stammsätze zu 1'164 Kundennummern beim CRM erfragen.
- 902 aktuelle Kunden haben keinen bekannten Ort.

</details>

## Aufgabe 7.3: Rückschau

<details>
<summary><strong>Tipp 1</strong></summary>

Zu Frage 1: Gehen Sie die Kontrollwerte des Tages durch. Welche sähen ohne den Beschluss anders aus? Zu Frage 2: Welche Prüfung aus den Reviews findet mehr als eine Art von Fehler?

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

Zu Frage 3: Was weiss `fakt_ansicht` heute über einen Besucher, der nicht angemeldet ist? Zu Frage 4: Welcher Ladelauf und welche View lesen bei jedem Start alle Events?

</details>

<details>
<summary><strong>Lösung</strong></summary>

Die Fragen sind offen, die Antworten hier sind Beispiele.

### Der Beschluss mit der grössten Wirkung (Frage 1)

Den Tag in Europe/Zurich abzuleiten und den Ladeschnitt auf 00.00 Uhr Schweizer Zeit zu legen (Aufgabe 1.3). Das verschiebt 10'053 Ansichten auf einen anderen Tag, entscheidet über 342 Events am Jahreswechsel und erklärt den Unterschied zwischen 184'342 und 184'460 Zeilen in `fakt_ansicht`. Ebenso gut lassen sich die Platzhalter `-1` und `-2` begründen: An `-1` hängen 1'902 Bestellpositionen und 4'055 Ansichten, an `-2` 99'571 Ansichten.

### Die erste automatische Prüfung (Frage 2)

Die Vollständigkeit jeder Fact Table gegen den Core Layer, mit Zeilen und Summe. Sie findet Fan-out, fehlende Nachträge und doppelte Läufe. Sie läuft als Folgetask des Ladetasks, schreibt ihr Ergebnis in `qualitaet` und benachrichtigt den Owner.

### Eine Dimension für Besucher (Frage 3)

`dim_besucher` hätte eine Zeile je Besucher, 143'693 im Geschäftsjahr. Der Platzhalter `-2` würde überflüssig, und Ansichten liessen sich nach Merkmalen der Besucher auswerten, ohne den Umweg über `dim_kunde`. Dafür kommt eine grosse, vertrauliche Dimension dazu. Die Verbindung von Besucher und Kunde ändert sich mit jeder Anmeldung und müsste selbst historisiert werden.

### Zehnmal so viele Events (Frage 4)

Zuerst wird der Ladelauf von `fakt_ansicht` zu langsam. Er zählt jedes Mal alle Events des Jahres neu, obwohl nur wenige Tage Nachträge haben. Danach folgt die View `core.event_sitzung`, die bei jeder Query alle Events sortiert. Abhilfe schafft, nur die Tage neu zu zählen, die der Stream betrifft, und die Sessions als Tabelle zu führen.

### Fürs Plenum

Jedes Team stellt eine Antwort vor, die anderen fragen nach. Zum Beispiel so:

- Welche Zahl des Tages hätte sich ohne den Beschluss geändert, den das Team genannt hat?
- Wer erfährt es, wenn die automatische Prüfung anschlägt, und wer entscheidet dann?
- Welche Frage von Tag 15 liesse sich mit einer Dimension für Besucher beantworten, die heute offen bleibt?

</details>
