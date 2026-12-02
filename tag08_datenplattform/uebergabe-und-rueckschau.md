# Übergabe und Rückschau

16.20 bis 16.45 Uhr.

## Auftrag

Die Plattform wird an Tag 15 weiterverwendet. Übergeben wird nicht der Stand
in Snowflake, sondern das, womit sich dieser Stand jederzeit neu herstellen
lässt: die Dateien im Repository, ihre Reihenfolge, die Kontrollwerte und die
fünf Governance-Angaben je Objekt. Die Reihenfolge aller Dateien steht in
[sql/00_setup/90_setup_wiederherstellen.sql](sql/00_setup/90_setup_wiederherstellen.sql).

## Aufgabe 7.1: Das Governance-Gate

| Format | Richtzeit | Sozialform |
|---|---|---|
| Code lesen | 5 Minuten | im Team |

### Ausgangslage

Ein Quality Gate prüft vor der Übergabe, ob jede Tabelle und View in CORE und
MART die fünf Angaben trägt.

### Material

[sql/40_qualitaet/governance_gate.sql](sql/40_qualitaet/governance_gate.sql)

### Aufgabe

1. Lesen Sie die Datei, ergänzen Sie die Lücke und führen Sie die Datei aus.
   Welche Objekte meldet das Gate?
2. Was meldet es für eine Tabelle, die jemand mit `CREATE OR REPLACE TABLE`
   neu aufgebaut hat, ohne danach `COMMENT ON TABLE` auszuführen?
3. Warum genügt es nicht, die Angaben in einem Worksheet oder Log
   festzuhalten?

### Ergebnis

Das Ergebnis des Gates und zwei Sätze zu den beiden Fragen.

## Aufgabe 7.2: Übergabe an Tag 15

| Format | Richtzeit | Sozialform |
|---|---|---|
| Vorlage ausfüllen | 5 Minuten | im Team, danach Tausch mit einem anderen Team |

### Ausgangslage

An Tag 15 arbeitet jemand mit der Plattform, der heute nicht dabei war.

### Material

[Übergabevorlage](vorlagen/uebergabe_vorlage.md)

### Aufgabe

1. Füllen Sie die Vorlage für Ihr Team aus.
2. Tauschen Sie dann mit einem anderen Team: Kann das andere Team allein aus
   Ihrem README sagen, in welcher Reihenfolge Ihre Dateien laufen und welche
   Zahl danach zu erwarten ist?

### Ergebnis

Ein README je Team und eine Rückmeldung des anderen Teams.

## Aufgabe 7.3: Rückschau

| Format | Richtzeit | Sozialform |
|---|---|---|
| offene Frage | 10 Minuten | im Team, eine Antwort im Plenum |

### Ausgangslage

Der Tag hat vier Sprints, drei Nachlieferungen und drei Reviews gesehen.

### Aufgabe

Diskutieren Sie im Team und halten Sie je Frage zwei bis drei Sätze fest:

1. Welcher Beschluss aus Teil 1 hat die meisten Zahlen des Tages beeinflusst?
2. Welche Prüfung würden Sie als Erste automatisieren, damit sie bei jedem
   Ladelauf läuft?
3. Ansichten ohne Anmeldung hängen heute am Platzhalter `-2` in `dim_kunde`.
   Was würde sich ändern, wenn die Plattform stattdessen eine eigene
   Dimension für Besucher führte?
4. Was würde zuerst nicht mehr funktionieren, wenn der Event Stream zehnmal
   so viele Events liefert?

### Ergebnis

Vier kurze Antworten; eine davon stellt das Team im Plenum vor.

Zum Nachbereiten, ausserhalb der Richtzeit: Legen Sie Ihre Skizze der
Zielarchitektur aus Tag 3, Übungsblock 4, neben die Plattform von heute.
Was hat sich bestätigt, was ist anders gebaut, und warum?

> [!TIP]
> Tipps und Lösung: [Lösungen/tag08_datenplattform/uebergabe-und-rueckschau.md](../Lösungen/tag08_datenplattform/uebergabe-und-rueckschau.md)
