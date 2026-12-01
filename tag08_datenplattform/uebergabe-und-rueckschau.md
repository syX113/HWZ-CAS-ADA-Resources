# Übergabe und Rückschau

16.20 bis 16.45 Uhr.

## Auftrag

Die Plattform wird an Tag 15 weiterverwendet. Übergeben wird nicht der Stand
in Snowflake, sondern das, womit sich dieser Stand jederzeit neu herstellen
lässt: die Dateien im Repository, ihre Reihenfolge, die Kontrollwerte und die
fünf Governance-Angaben je Objekt. Die Reihenfolge aller Dateien steht in
[sql/00_setup/90_setup_wiederherstellen.sql](sql/00_setup/90_setup_wiederherstellen.sql).

---

## Aufgabe 7.1: Das Governance-Gate

**Situation.** Ein Quality Gate prüft vor der Übergabe, ob jede Tabelle und
View in CORE und MART die fünf Angaben trägt.

**Frage.** Lesen Sie
[sql/40_qualitaet/governance_gate.sql](sql/40_qualitaet/governance_gate.sql),
ergänzen Sie die Lücke und führen Sie die Datei aus. Welche Objekte meldet das
Gate? Was meldet es für eine Tabelle, die jemand mit `CREATE OR REPLACE TABLE`
neu aufgebaut hat, ohne danach `COMMENT ON TABLE` auszuführen? Warum genügt es
nicht, die Angaben in einem Arbeitsblatt oder Protokoll festzuhalten?

**Erwartet.** Das Ergebnis des Gates und zwei Sätze zu den beiden Fragen.

## Aufgabe 7.2: Übergabe an Tag 15

**Situation.** An Tag 15 arbeitet jemand mit der Plattform, der heute nicht
dabei war.

**Frage.** Füllen Sie die [Übergabevorlage](vorlagen/uebergabe_vorlage.md) für
Ihr Team aus. Tauschen Sie dann mit einem anderen Team: Kann das andere Team
allein aus Ihrem README sagen, in welcher Reihenfolge Ihre Dateien laufen und
welche Zahl danach zu erwarten ist?

**Erwartet.** Ein README je Team und eine Rückmeldung des anderen Teams.

## Aufgabe 7.3: Rückschau

**Situation.** Der Tag hat vier Sprints, drei Nachlieferungen und drei
Reviews gesehen.

**Frage.** Diskutieren Sie im Team und halten Sie je Frage zwei bis drei Sätze
fest:

1. Welcher Beschluss aus Teil 1 hat die meisten Zahlen des Tages beeinflusst?
2. Welche Prüfung würden Sie als Erste automatisieren, damit sie bei jedem
   Ladelauf läuft?
3. Ansichten ohne Anmeldung hängen heute am Platzhalter `-2` in `dim_kunde`.
   Was würde sich ändern, wenn die Plattform stattdessen eine eigene
   Dimension für Besucher führte?
4. Was würde zuerst nicht mehr funktionieren, wenn der Ereignisstrom zehnmal
   so viele Ereignisse liefert?

**Erwartet.** Vier kurze Antworten; eine davon stellt das Team im Plenum vor.
