# Übergabe und Rückschau

Übergabe und Rückschau dauern von 16.20 bis 16.45 Uhr.

## Auftrag

Die Plattform wird an Tag 15 weiterverwendet. Übergeben wird nicht der Stand
in Snowflake, sondern das, womit sich dieser Stand jederzeit neu herstellen
lässt: die Dateien im Repository, ihre Reihenfolge, die Kontrollwerte und die
fünf Governance-Angaben je Objekt. Die Reihenfolge aller Dateien steht in
[sql/00_setup/90_setup_wiederherstellen.sql](sql/00_setup/90_setup_wiederherstellen.sql).

## Aufgabe 7.1: Das Governance-Gate

Im Team, 5 Minuten.

### Ausgangslage

Vor der Übergabe möchte die Datenschutzverantwortliche wissen, ob jede
Tabelle und View in CORE und MART einen Owner und eine Einstufung hat. Statt
einer Liste von Hand prüft ein Quality Gate, ob jedes Objekt die fünf Angaben
trägt.

### Unterlagen

[sql/40_qualitaet/governance_gate.sql](sql/40_qualitaet/governance_gate.sql)

### Aufgabe

1. Lesen Sie die Datei, ergänzen Sie die Lücke und führen Sie die Datei aus.
   Welche Objekte meldet das Gate?
2. Was meldet es für eine Tabelle, die jemand mit `CREATE OR REPLACE TABLE`
   neu aufgebaut hat, ohne danach `COMMENT ON TABLE` auszuführen?
3. Warum genügt es nicht, die Angaben in einem Worksheet oder Log
   festzuhalten?

Notieren Sie das Ergebnis des Gates und zu Frage 2 und 3 je einen Satz.

## Aufgabe 7.2: Übergabe an Tag 15

Im Team, 5 Minuten, danach Tausch mit einem anderen Team.

### Ausgangslage

An Tag 15 baut jemand auf der Plattform ein Dashboard und den Anwendungsfall
«Chat to Data», ohne heute dabei gewesen zu sein. Rückfragen sind dann nicht
mehr möglich.

### Unterlagen

[Übergabevorlage](vorlagen/uebergabe_vorlage.md)

### Aufgabe

1. Füllen Sie die Vorlage für Ihr Team aus.
2. Tauschen Sie dann mit einem anderen Team. Kann das andere Team allein aus
   Ihrem README sagen, in welcher Reihenfolge Ihre Dateien laufen und welche
   Zahl danach zu erwarten ist?

Am Ende hat jedes Team ein README und eine Rückmeldung des anderen Teams.

## Aufgabe 7.3: Rückschau

Im Team, 10 Minuten, danach 5 Minuten im Plenum.

### Ausgangslage

Nach dem Kurs betreibt ein Datenteam mit zwei Personen die Plattform. Es will
wissen, welche Erfahrungen aus dem Projekttag für den Betrieb zählen. Der Tag
hatte vier Sprints, drei Nachlieferungen und drei Reviews.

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

Eine der vier Antworten stellt Ihr Team danach im Plenum vor.

Zum Nachbereiten nach dem Kurstag: Legen Sie Ihre Skizze aus der Übung
«Zielarchitektur skizzieren» von Tag 3 neben die Plattform von heute. Was hat
sich bestätigt, was ist anders gebaut, und warum?

> [!TIP]
> Tipps und Lösung: [Lösungen/tag08_datenplattform/uebergabe-und-rueckschau.md](../Lösungen/tag08_datenplattform/uebergabe-und-rueckschau.md)
