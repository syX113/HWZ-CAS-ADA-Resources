# CAS Applied Data Analytics, Snowflake-Instanzen

Dieser Ordner des Kursrepositorys enthält den ladefertigen Datenbestand und die
Skripte, mit denen daraus N Snowflake-Instanzen eingerichtet werden. Jede
Teilnehmerin und jeder Teilnehmer legt ein eigenes Trial-Konto an; eine GitHub
Action richtet danach alle Instanzen gleich ein.

> **Nicht ausgeführt.** Die Skripte sind gegen die Snowflake-Dokumentation
> geschrieben und die Erwartungswerte der Abnahme sind gegen den Datenbestand
> verifiziert. Gegen ein echtes Snowflake-Konto sind sie nicht gelaufen. Der
> erste Lauf gehört auf eine Wegwerf-Instanz, nicht auf zwanzig gleichzeitig.

## Was je Instanz entsteht

| Objekt | Inhalt |
|---|---|
| Acht Datenbanken | SHOP, CRM, PIM, LAGER, RETOURE, ALTSYSTEM, WEB, REFERENZ, je mit Schema RAW |
| 15 Tabellen | Der vollständige Datenbestand, 3,6 Millionen Zeilen |
| Warehouse CAS_WH | XSMALL, Auto-Suspend nach 60 Sekunden |
| Resource Monitor | 60 Kredite je Monat, Warehouse wird bei 90 Prozent angehalten |
| 20 Benutzer | KURS01 bis KURS20, gemeinsames Passwort, ACCOUNTADMIN |
| Rolle KURS | Leserecht auf allen acht Datenbanken |
| Datenbank ARBEIT | Arbeitsbereich, Snowpark-Nachweise, Stage für eigene Pakete |
| Datenbank WERKSTATT | API-Integration und Git-Repository für Workspaces |

## Ablauf

### Einmalig vorbereiten

1. Secrets im Repository setzen (Settings, Secrets and variables, Actions):
   - `KURS_PASSWORT`, das gemeinsame Passwort der zwanzig Kursbenutzer
   - `GIT_TOKEN` und `GIT_BENUTZER`, nur bei privatem Repository
2. `instanzen.yml` verweist unter `vorgaben` bereits auf dieses Repository
   (`git_praefix`, `git_origin`). Bei einem Umzug dort anpassen.

### Je Teilnehmerin

1. Trial-Konto anlegen unter `signup.snowflake.com`. Cloud und Region sind frei
   wählbar; die Edition sollte Enterprise sein, damit Multi-Cluster-Warehouses
   und Notebooks zur Verfügung stehen.
2. Kontokennung, Benutzername und Passwort melden. Die Kontokennung steht im
   Snowsight unten links im Kontomenü und hat die Form `ORGKENNUNG-KONTOKENNUNG`.
3. Passwort als GitHub Secret hinterlegen, benannt wie im Feld `secret` des
   Eintrags, etwa `SNOWFLAKE_PASSWORT_TEILNEHMER_01`.
4. Eintrag in `Snowflake Setup/instanzen.yml` ergänzen und auf `main` pushen.
   Der Push löst den Workflow `.github/workflows/snowflake-instanzen-einrichten.yml`
   aus. Einträge mit der Kontokennung `ORGKENNUNG-KONTOKENNUNG` sind Platzhalter
   und werden übersprungen. Von Hand startet der Workflow unter **Actions**,
   wahlweise für eine einzelne Instanz oder nur für die Abnahme.

### Nach dem Lauf

Ein manueller Schritt bleibt je Instanz: Für Python-Pakete aus dem
Anaconda-Kanal muss ACCOUNTADMIN die Nutzungsbedingungen im Snowsight unter
**Admin, Billing & Terms** einmalig bestätigen. Das lässt sich nicht per SQL
auslösen. Ohne die Bestätigung schlägt jede Funktion mit einer `PACKAGES`-Angabe
fehl, darunter die Prozedur `ARBEIT.SNOWPARK.PROBE_BESTELLUNGEN`.

## Aufbau des Ordners

```
Snowflake Setup/
├── instanzen.yml                Liste der Instanzen, ohne Passwörter
├── daten/                       Ladefertiger Datenbestand, 62 MB
│   ├── MANIFEST.json            Grösse und Prüfsumme je Datei
│   ├── shop/ crm/ pim/ lager/ retoure/ altsystem/ web/ referenz/
├── sql/
│   ├── 00_konto.sql             Warehouse, Resource Monitor, Anmelderichtlinie
│   ├── 10_datenbanken.sql       Datenbanken, Dateiformate, Stage, Tabellen
│   ├── 20_laden.sql             COPY INTO je Tabelle
│   ├── 30_benutzer.sql          Rolle KURS und zwanzig Benutzer
│   ├── 40_snowpark.sql          Arbeitsdatenbank und zwei Nachweise
│   ├── 50_git.sql               API-Integration und Git-Repository
│   └── 90_abnahme.sql           37 Prüfungen gegen die Kontrollwerte
├── werkzeug/
│   ├── aufbereiten.py           Kursstand zu ladefertigen Dateien
│   ├── einrichten.py            Richtet eine Instanz ein
│   ├── manifest_pruefen.py      Prüft den Datenbestand vor dem Laden
│   └── anforderungen.txt
└── README.md

.github/workflows/snowflake-instanzen-einrichten.yml   Matrix über alle Instanzen
                                                     (im Wurzelordner des Repositorys)
```

## Der Datenbestand

Die Dateien unter `daten/` sind aus dem Kursstand erzeugt. Aus 840 Einzeldateien
wurde je Zieltabelle eine gepackte Datei; Tabellen mit mehreren Quelldateien
tragen die zusätzliche Spalte `quelldatei`.

| Tabelle | Zeilen | Datei |
|---|---|---|
| SHOP.RAW.BESTELLUNG | 58'110 | shop/bestellung.csv.gz |
| SHOP.RAW.BESTELLPOSITION | 84'310 | shop/bestellposition.csv.gz |
| CRM.RAW.KUNDE | 262'878 | crm/kunde.csv.gz |
| PIM.RAW.ARTIKEL | 29'120 | pim/artikel.csv.gz |
| PIM.RAW.PREISHISTORIE | 49'429 | pim/preishistorie.csv.gz |
| LAGER.RAW.BESTAND | 1'782'501 | lager/bestand.csv.gz |
| RETOURE.RAW.RETOURE | 8'581 | retoure/retoure.csv.gz |
| ALTSYSTEM.RAW.RECHNUNGSZEILE | 516'384 | altsystem/rechnungszeile.csv.gz |
| ALTSYSTEM.RAW.ARTIKELCODE | 3'955 | altsystem/artikelcode.csv |
| WEB.RAW.EVENT | 830'157 | web/event.jsonl.gz |
| REFERENZ.RAW.LAGER, KANAL, RETOURENGRUND | 10, 7, 6 | referenz/ |
| REFERENZ.RAW.FEIERTAG, WECHSELKURS | 46, 1 | referenz/ |

Der Kursstand in der ursprünglichen Form mit 365 Tagesdateien liegt im
Wurzelordner des Repositorys unter `daten/`. Die Übungen arbeiten mit dieser
Form, weil dort die Dateistruktur selbst Unterrichtsgegenstand ist. Die
ladefertigen Dateien hier sind inhaltlich identisch und mit `aufbereiten.py`
aus `daten/` erzeugt.

### Zwei Abweichungen gegenüber dem Kursstand

**Die Spalte `alter` heisst in Snowflake `alter_jahre`.** ALTER ist ein
reserviertes Wort und müsste in jeder Abfrage in Anführungszeichen stehen.

**Der Ereignisstrom liegt als VARIANT.** `WEB.RAW.EVENT` hat zwei Spalten:
`quelldatei` und `satz`. Der Zugriff erfolgt über `satz:event_id::VARCHAR`. Das
Auflösen in Spalten ist Aufgabe der Kernschicht und damit des Unterrichts.

## Abnahme

Nach jedem Lauf prüft `90_abnahme.sql` 37 Werte: Zeilenzahlen je Tabelle,
Herkunft der Zeilen, inhaltliche Kontrollwerte, drei Summen, den Ereignisstrom
und die Latin-1-Dekodierung. Weicht ein Wert ab, schlägt der Job fehl und nennt
Prüfung, Erwartungswert und gemessenen Wert.

Die Erwartungswerte sind gegen den Datenbestand verifiziert, nicht aus
KONTROLLWERTE.md abgeschrieben.

## Bekannte Risiken

**Mehrfaktor-Anmeldung.** Snowflake führt die Pflicht zur MFA für
Passwort-Anmeldungen schrittweise ein. Zwanzig Benutzer mit gemeinsamem Passwort
funktionieren nur, solange die Anmelderichtlinie mit `MFA_ENROLLMENT = OPTIONAL`
greift. Die Dokumentation bezeichnet diesen Wert als nur noch aus
Kompatibilitätsgründen vorhanden. Fällt er weg, bleiben zwei Wege: Die
Kursbenutzer richten MFA ein, oder sie werden auf Schlüsselpaare umgestellt.

**Passwort der Administrationsverbindung.** Die Action meldet sich mit Passwort
an. Verlangt Snowflake für diesen Benutzer MFA, schlägt der Lauf fehl. In diesem
Fall ist für die Action ein Benutzer mit Schlüsselpaar anzulegen; der Connector
unterstützt das über `private_key_file`.

**Trial-Guthaben.** Ein Trial startet mit 400 Dollar. Der Resource Monitor
begrenzt auf 60 Kredite je Monat und hält das Warehouse bei 90 Prozent an. Ein
Ladelauf verbraucht nach Schätzung unter einem Kredit; die Schätzung ist nicht
gemessen.

**Laufzeit.** Der Ladelauf überträgt 62 MB je Instanz. Bei vier gleichzeitigen
Jobs und zwölf Instanzen ist mit rund einer halben Stunde zu rechnen.

## Einzelne Instanz von Hand einrichten

```bash
cd "Snowflake Setup"
pip install -r werkzeug/anforderungen.txt
export SNOWFLAKE_PASSWORT='...'      # Administrationsbenutzer der Instanz
export KURS_PASSWORT='...'           # gemeinsames Passwort der 20 Kursbenutzer
python3 werkzeug/einrichten.py --instanz teilnehmer-01 --laut
```

Nur prüfen, ohne etwas anzulegen:

```bash
python3 werkzeug/einrichten.py --instanz teilnehmer-01 --nur-abnahme
```

## Datenbestand neu erzeugen

Nur nötig, wenn sich der Kursstand unter `daten/` im Wurzelordner ändert:

```bash
cd "Snowflake Setup"
python3 werkzeug/aufbereiten.py --kursstand ../daten --ziel daten
```

Das Skript liest gepackte und ungepackte Quelldateien und schreibt
`daten/MANIFEST.json` mit Grösse und Prüfsumme je Datei neu. Die gepackten
Dateien entstehen ohne Zeitstempel: Ein Lauf auf unverändertem Kursstand
erzeugt dieselben Prüfsummen.
