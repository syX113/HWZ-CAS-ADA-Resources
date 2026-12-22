# Sprint 2a: Core Layer

Aufgabe: [tag08_datenplattform/sprint-2a_core-layer.md](../../tag08_datenplattform/sprint-2a_core-layer.md)

## Aufgabe 3.1: Core Layer aufbauen

Tipps und Lösung stehen je Team in einer eigenen Datei:

| Team | Tipps und Lösung | Lösungs-SQL |
|---|---|---|
| A | [sql/20_core/team-a_bestellung_kunde.md](sql/20_core/team-a_bestellung_kunde.md) | [team-a_bestellung_kunde_loesung.sql](sql/20_core/team-a_bestellung_kunde_loesung.sql) |
| B | [sql/20_core/team-b_event_artikel.md](sql/20_core/team-b_event_artikel.md) | [team-b_event_artikel_loesung.sql](sql/20_core/team-b_event_artikel_loesung.sql) |
| C | [sql/20_core/team-c_bestand.md](sql/20_core/team-c_bestand.md) | [team-c_bestand_loesung.sql](sql/20_core/team-c_bestand_loesung.sql) |
| D | [sql/20_core/team-d_retoure.md](sql/20_core/team-d_retoure.md) | [team-d_retoure_loesung.sql](sql/20_core/team-d_retoure_loesung.sql) |

## Aufgabe 3.2: Bereinigen oder verwerfen

<details>
<summary><strong>Tipp 1</strong></summary>

Fragen Sie je Fall: Ist der richtige Wert eindeutig bekannt? Dann lässt er sich korrigieren. Trägt die Zeile Information, die sonst fehlt? Dann wird sie behalten. Verwerfen bleibt für Zeilen, die nichts Neues enthalten.

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

Die Kosten der Komma-Preise stehen in der letzten Query des Gerüsts von Team A: `valid_revenue` gegen `revenue_if_dropped`.

</details>

<details>
<summary><strong>Lösung</strong></summary>

Korrigiert werden die zwölf Preise, verworfen nur die doppelten Kundenzeilen. Alles andere bleibt im Core Layer und erhält, wo der Bezug fehlt, ein Kennzeichen.

### Entscheide je Fall (Frage 1)

| Fall | Entscheidung | Begründung und Kosten |
|---|---|---|
| 12 Preise mit Dezimalkomma | korrigieren, kennzeichnen (`hatte_komma`) | `12,50` meint eindeutig 12.50. |
| 141 Positionen ohne Bestellung | kennzeichnen (`hat_bestellung`), behalten, nicht in die Fact Table | Ohne Bestellung fehlen Tag, Kunde und Kanal. 123 stammen aus der leeren Datei vom 12.2.; Team A fordert beim Shop eine Nachlieferung an. 18 tragen Nummern B99..., dazu braucht es eine Rückfrage an die Quelle. |
| 25 Bestellungen ohne Status | behalten, als nicht storniert zählen | Storniert ist, was als storniert erfasst ist. `COALESCE(status = 'storniert', FALSE)` hält die Regel fest; die 25 Bestellungen tragen 1'963.35 CHF zum Umsatz bei (Tag 7). |
| Kundendubletten 37, 38, 39 | verwerfen | Die zweite Zeile unterscheidet sich nur in der Schreibweise des Namens. Behalten wird die normale Schreibweise; 114 Zeilen fallen weg, aus 262'878 werden 262'764. |
| 53 Retouren ohne Bestellung | kennzeichnen (`ist_ohne_bestellbezug`), behalten | Die Retoure ist geschehen, der Retourwert von 5'836.40 CHF ist echt. Nur der Bezug fehlt. |

Jede Entscheidung steht im Kopfkommentar der Datei, zusammen mit der Zahl der betroffenen Zeilen. Wenn Team A die Positionen ohne Bestellung löscht, verschwindet auch der Hinweis auf die leere Datei vom 12.2. Mit dem Kennzeichen lässt sich nach einer Nachlieferung prüfen, ob sie nun eine Bestellung finden.

### Zwölf Preise mit Komma (Frage 2)

Der gültige Umsatz beträgt 4'299'423.38 CHF. Ohne die zwölf Positionen wären es 4'298'437.86 CHF, also 985.52 CHF weniger.

</details>

## Aufgabe 3.3: Zwei Zahlen für Sessions

<details>
<summary><strong>Tipp 1</strong></summary>

Spielen Sie den Fall auf einem Zeitstrahl durch: Event um 10.00 Uhr, nächstes um 10.50 Uhr. Wie viele Sessions nach der 30-Minuten-Regel? Und wenn ein Late Event um 10.25 Uhr eintrifft?

</details>

<details>
<summary><strong>Tipp 2</strong></summary>

Zu Frage 1: Wer legt fest, wann eine neue `sitzung_id` beginnt, und kennt die Plattform diese Regel? Zu Frage 3: Welche Angaben wandern auf der Plattform mit dem Objekt mit?

</details>

<details>
<summary><strong>Lösung</strong></summary>

Beide Zahlen sind richtig. Sie zählen nach zwei verschiedenen Definitionen einer Session.

### Zwei Definitionen (Frage 1)

`sitzung_id` vergibt das Tracking-Werkzeug nach einer eigenen Regel, die der Plattform nicht bekannt ist. `core.event_sitzung` bildet Sessions nach der Regel aus Tag 7, und diese legt die Plattform selbst fest.

### Ein nachgetragenes Event (Frage 2)

Fällt das Event mitten in die Pause von 50 Minuten, entstehen zwei Pausen von je rund 25 Minuten. Nach der 30-Minuten-Regel werden aus zwei Sessions eine, die Zahl sinkt um eins. Die Zahl der Quelle bleibt gleich, solange das Event eine bekannte `sitzung_id` trägt. Bei einer abgeleiteten Grösse wie der Session ist es also kein Fehler, wenn die Zahl nach einer Nachlieferung kleiner wird.

### Wo die Regel steht (Frage 3)

Im Kommentar von `core.event_sitzung`. Geht die Zahl regelmässig an andere Abteilungen, gehört die Regel in einen Data Contract.

### Antwort an das Marketing

«Nach der Regel der Plattform, also mit einer neuen Session nach mehr als 30 Minuten ohne Event, zählen wir für 2025 bisher 205'672 Sessions. Das Tracking-Werkzeug zählt nach einer eigenen Regel 183'740. Bitte nennen Sie im Bericht die Regel und den Stand der Daten. Mit den Nachlieferungen ändert sich die Zahl noch leicht.»

Nach allen drei Nachlieferungen sind es 206'073 Sessions nach der 30-Minuten-Regel und 184'048 laut Quelle.

</details>
