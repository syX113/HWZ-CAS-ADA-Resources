# Snowflake Setup

Richtet ein Snowflake-Konto für die Tage 7 und 8 ein: Warehouse, acht
Quelldatenbanken mit dem Datenbestand 2025 und eine Verbindung zu diesem
Repository. Ein SQL-Skript, im Browser ausgeführt. Kein Python, keine GitHub
Action, keine Passwörter im Repository.

| Datei | Wer | Wann |
|---|---|---|
| [`setup.sql`](setup.sql) | alle, im eigenen Trial-Konto; Kursleitung auf der Kursinstanz | vor Tag 7 |
| [`kursbenutzer.sql`](kursbenutzer.sql) | Kursleitung, nur auf der Kursinstanz | vor Tag 8 |

## Vor Tag 7: alle Teilnehmenden

1. Trial-Konto anlegen unter [signup.snowflake.com](https://signup.snowflake.com/).
   Edition Enterprise; Cloud und Region sind frei wählbar.
2. Im Snowsight ein leeres SQL-Arbeitsblatt öffnen.
3. [`setup.sql`](setup.sql) hier auf GitHub öffnen, mit *Copy raw file*
   kopieren und ins Arbeitsblatt einfügen.
4. Alles ausführen: *Run All* beim Ausführen-Pfeil oben rechts, oder
   Ctrl+Shift+Enter (Mac: Cmd+Shift+Return).

Nach wenigen Minuten zeigt die letzte Abfrage 39 Kontrollwerte. In jeder Zeile
steht `ok`.

## Vor Tag 8: Kursleitung, einmal

An Tag 8 arbeiten alle Teams auf derselben Instanz.

1. Auf dieser Instanz `setup.sql` ausführen wie oben.
2. [`kursbenutzer.sql`](kursbenutzer.sql) einfügen, in Zeile 27 ein
   Startpasswort eintragen, alles ausführen. Es entstehen die Benutzer
   `KURS01` bis `KURS20`. Jede Person setzt beim ersten Anmelden ein eigenes
   Passwort.
3. Die Plattform des Projekttags einrichten:
   [`tag08_datenplattform/sql/00_setup/`](../tag08_datenplattform/sql/00_setup/).

## Was entsteht

| Objekt | Inhalt |
|---|---|
| Warehouse `CAS_WH` | XSMALL, hält nach 60 Sekunden ohne Abfrage an |
| Resource Monitor `CAS_WH_RM` | stoppt das Warehouse bei 60 Credits im Monat |
| `WERKSTATT.GIT.KURSREPOSITORY` | Verbindung zu diesem Repository, Integration `GITHUB_INTEGRATION` |
| `SHOP`, `CRM`, `PIM`, `LAGER`, `RETOURE`, `ALTSYSTEM`, `WEB`, `REFERENZ` | je Quellsystem eine Datenbank mit Schema `RAW`; 15 Tabellen, 3.6 Mio. Zeilen |
| `ARBEIT` | leer, für eigene Tabellen ab Tag 7 |

Die Daten kommen aus dem Ordner [`daten/`](../daten/): Snowflake kopiert die
Lieferdateien aus dem Repository in die interne Ablage
`REFERENZ.RAW.ANLIEFERUNG` und lädt sie von dort mit `COPY INTO`. Tabellen aus
mehreren Lieferdateien haben die Spalte `quelldatei`.

Zwei Abweichungen gegenüber den Dateien:

- Die Spalte `alter` heisst `alter_jahre`. `ALTER` ist in Snowflake ein
  reserviertes Wort.
- Der Ereignisstrom liegt unverändert als `VARIANT` in der Spalte `satz`,
  Zugriff etwa mit `satz:event_id::VARCHAR`.

## Wenn etwas nicht klappt

| Beobachtung | Abhilfe |
|---|---|
| Meldung zu fehlenden Rechten | Oben links die Rolle `ACCOUNTADMIN` wählen und neu starten. |
| Fehler beim Kopieren aus dem Repository | Verbindung prüfen: `LIST @WERKSTATT.GIT.KURSREPOSITORY/branches/main/daten/pim/;` muss zwei Dateien zeigen. |
| Eine Zeile mit `ABWEICHUNG` | Skript nochmals ausführen. Es ist wiederholbar und lässt eigene Tabellen in `ARBEIT` stehen. |

Die Skripte folgen der Snowflake-Dokumentation, die Kontrollwerte sind gegen
den Datenbestand nachgerechnet. Vor dem Kurs einmal auf einem eigenen
Trial-Konto durchlaufen lassen: Ein Lauf auf einem echten Konto fehlt noch.
