# Snowflake Setup

`setup.sql` richtet ein Snowflake-Konto für die Tage 7 und 8 ein: ein Warehouse,
acht Quelldatenbanken mit dem Datenbestand 2025 und eine Verbindung zu diesem
Repository. Das Skript läuft im Browser in Snowsight; installieren müssen Sie
nichts, und ein GitHub-Konto brauchen Sie dafür nicht.

| Datei | Wer | Wann |
|---|---|---|
| [`setup.sql`](setup.sql) | alle, im eigenen Trial-Konto; Kursleitung auf der Kursinstanz | vor Tag 7 |
| [`kursbenutzer.sql`](kursbenutzer.sql) | Kursleitung, nur auf der Kursinstanz | vor Tag 8 |

```mermaid
flowchart LR
    G["GitHub<br/>Ordner daten/"] -->|"Git Repository"| R["WERKSTATT.GIT<br/>KURSREPOSITORY"]
    R -->|"COPY FILES"| S["Internal Stage<br/>REFERENZ.RAW.ANLIEFERUNG"]
    S -->|"COPY INTO"| T["Raw Layer<br/>SHOP.RAW, CRM.RAW, …"]
    T --> K["Kontrolle<br/>39 Zeilen mit ok"]
```

## Vor Tag 7: alle Teilnehmenden

1. Trial-Konto anlegen unter [signup.snowflake.com](https://signup.snowflake.com/).
   Edition Enterprise; Cloud und Region sind frei wählbar. Ein Trial-Konto
   läuft 30 Tage, deshalb erst in den zwei Wochen vor Tag 7 anlegen.
2. In Snowsight ein leeres SQL Worksheet öffnen.
3. [`setup.sql`](setup.sql) hier auf GitHub öffnen, mit *Copy raw file*
   kopieren und ins Worksheet einfügen.
4. Alles ausführen: *Run All* im Menü neben dem Run-Button oben rechts, oder
   Ctrl+Shift+Enter (Mac: Cmd+Shift+Return).

Nach wenigen Minuten zeigt die letzte Query 39 Kontrollwerte. In jeder Zeile
steht `ok`.

## Vor Tag 8: Kursleitung, einmal

An Tag 8 arbeiten alle Teams auf derselben Instanz. Sie bleibt bis Tag 15
bestehen; ein Trial-Konto reicht dafür nur, wenn zwischen Einrichten und
Tag 15 höchstens 30 Tage liegen.

1. Auf dieser Instanz `setup.sql` ausführen wie oben.
2. [`kursbenutzer.sql`](kursbenutzer.sql) einfügen, in Zeile 27 ein
   Startpasswort eintragen, alles ausführen. Es entstehen die Benutzer
   `KURS01` bis `KURS20`. Jede Person setzt beim ersten Anmelden ein eigenes
   Passwort. Ist die Kursinstanz kein Trial-Konto, verlangt Snowflake
   zusätzlich Multi-Factor Authentication (MFA), etwa mit einer App auf dem
   Telefon.
3. Die Plattform des Projekttags einrichten:
   [`tag08_datenplattform/sql/00_setup/`](../tag08_datenplattform/sql/00_setup/00_setup_plattform.sql).

> [!WARNING]
> Die Datei mit dem eingetragenen Startpasswort nicht speichern und nicht ins
> Repository übernehmen.

## Was entsteht

| Objekt | Inhalt |
|---|---|
| Warehouse `CAS_WH` | XSMALL, hält nach 60 Sekunden ohne Query an |
| Resource Monitor `CAS_WH_RM` | stoppt das Warehouse bei 60 Credits im Monat |
| `WERKSTATT.GIT.KURSREPOSITORY` | Verbindung zu diesem Repository, Integration `GITHUB_INTEGRATION` |
| `SHOP`, `CRM`, `PIM`, `LAGER`, `RETOURE`, `ALTSYSTEM`, `WEB`, `REFERENZ` | je Quellsystem eine Datenbank mit Schema `RAW`; 15 Tabellen, 3.6 Mio. Zeilen |
| `ARBEIT` | leer, für eigene Tabellen ab Tag 7 |

Die Daten kommen aus dem Ordner [`daten/`](../daten/LIESMICH.md): Snowflake kopiert die
Lieferdateien aus dem Repository in die Internal Stage
`REFERENZ.RAW.ANLIEFERUNG` und lädt sie von dort mit `COPY INTO`. Tabellen aus
mehreren Lieferdateien haben die Spalte `quelldatei`.

Zwei Abweichungen gegenüber den Dateien:

- Die Spalte `alter` heisst `alter_jahre`. `ALTER` ist in Snowflake ein
  reserviertes Wort.
- Der Event Stream liegt unverändert als `VARIANT` in der Spalte `satz`,
  Zugriff etwa mit `satz:event_id::VARCHAR`.

## Wenn etwas nicht klappt

| Beobachtung | Abhilfe |
|---|---|
| Meldung zu fehlenden Rechten | Oben links die Rolle `ACCOUNTADMIN` wählen und neu starten. |
| Fehler beim Kopieren aus dem Repository | Verbindung prüfen: `LIST @WERKSTATT.GIT.KURSREPOSITORY/branches/main/daten/pim/;` muss zwei Dateien zeigen. |
| Eine Zeile mit `ABWEICHUNG` | Skript nochmals ausführen. Es ist wiederholbar und lässt eigene Tabellen in `ARBEIT` stehen. |

> [!NOTE]
> Die Skripte folgen der Snowflake-Dokumentation, die Kontrollwerte sind gegen
> den Datenbestand nachgerechnet. Ein Lauf auf einem echten Konto steht noch
> aus: Vor dem Kurs einmal auf einem eigenen Trial-Konto durchlaufen lassen.
