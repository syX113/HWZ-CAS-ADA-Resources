"""Prüft die Referenzlösung von Tag 8 mit DuckDB über die Dateien in daten/.

Die Referenzlösung steht in Snowflake-Syntax im Ordner sql/. Dieses Skript
baut dieselben Layers lokal in DuckDB nach, in derselben Logik und mit
denselben Tabellennamen, und vergleicht jede Zahl, die in den Aufgaben und
Lösungen von Tag 8 genannt wird, mit ihrem Kontrollwert.

Aufruf aus dem Hauptordner des Repositorys:

    uv run python "Lösungen/tag08_datenplattform/pruefung_duckdb.py"

Laufzeit unter einer Minute, die Datenbank liegt im Arbeitsspeicher. Wo DuckDB
anders schreibt als Snowflake, steht ein Kommentar «Snowflake: ...»; die
Übersicht steht in README.md dieses Ordners.

Was lokal nicht nachgebildet wird: Stage, FILE FORMAT, COPY INTO, STREAM und
TASK. Das Laden der Dateien übernimmt read_csv beziehungsweise
read_json_objects; den STREAM ersetzt ein Filter auf geladen_am.
"""
from __future__ import annotations

import datetime as dt
import sys
from pathlib import Path

import duckdb

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT))
from tools import paths  # noqa: E402
from tools.checks import check, finish  # noqa: E402

DATA = paths.DATA


def run(con: duckdb.DuckDBPyConnection, sql: str) -> None:
    """Führt mehrere Anweisungen aus, getrennt durch ';' am Zeilenende."""
    for statement in sql.split(";\n"):
        if statement.strip():
            con.execute(statement)


def one(con: duckdb.DuckDBPyConnection, sql: str):
    """Erster Wert der ersten Zeile."""
    return con.execute(sql).fetchone()[0]


def rows(con: duckdb.DuckDBPyConnection, sql: str) -> list[tuple]:
    return con.execute(sql).fetchall()


def files(folder: Path, pattern: str) -> list[Path]:
    return sorted(folder.glob(pattern))


def sql_list(items: list[Path]) -> str:
    return "[" + ", ".join(f"'{p}'" for p in items) + "]"


# --------------------------------------------------------------------------
# Verbindung und Hilfsmakros
# --------------------------------------------------------------------------
con = duckdb.connect()
con.execute("SET TimeZone = 'UTC'")
for schema in ["plattform", "raw_referenz", "raw_shop", "raw_crm", "raw_pim", "raw_lager",
               "raw_retoure", "raw_web", "core", "mart", "qualitaet"]:
    con.execute(f"CREATE SCHEMA {schema}")
run(con, """
-- Snowflake kennt CONVERT_TIMEZONE(quelle, ziel, timestamp) und IFF
CREATE MACRO convert_timezone(source_tz, target_tz, ts) AS timezone(target_tz, timezone(source_tz, ts));
CREATE MACRO iff(c, a, b) AS CASE WHEN c THEN a ELSE b END
""")
print("Tag 8, Prüfung der Referenzlösung mit DuckDB", duckdb.__version__)

# Lieferdateien für den Raw Layer mit Herkunft: quelldatei relativ zur Landing Zone, Zeilennummer je Datei
RAW_SELECT = ("replace(filename, '{data}/', '') AS quelldatei, "
              "row_number() OVER (PARTITION BY filename) AS zeilennummer, "
              "TIMESTAMP '{loaded}' AS geladen_am").replace("{data}", str(DATA))
COURSE_DAY = dt.date.today().isoformat()


def raw_csv(table: str, file_list: list[Path], loaded: str = "10:00", latin1: bool = False) -> None:
    """Lädt CSV-Dateien unverändert, alle Spalten als Text."""
    enc = ", encoding = 'latin-1'" if latin1 else ""
    con.execute(f"""
        CREATE TABLE {table} AS
        SELECT * EXCLUDE (filename), {RAW_SELECT.replace('{loaded}', COURSE_DAY + ' ' + loaded)}
        FROM read_csv({sql_list(file_list)}, delim = ';', header = true, all_varchar = true,
                      filename = true{enc})""")


# ==========================================================================
# Plattform-Team: Referenzdaten, dim_datum, dim_kanal (sql/00_setup)
# ==========================================================================
raw_csv("raw_referenz.kanal", [paths.REFERENCE / "kanal.csv"])
con.execute(f"""
    CREATE TABLE raw_referenz.feiertag AS
    SELECT json AS satz FROM read_json_objects('{paths.REFERENCE / 'feiertage_ch_2025.json'}', format = 'array')""")
run(con, """
CREATE TABLE mart.dim_datum AS
WITH days AS (
    -- Snowflake: ROW_NUMBER() OVER (ORDER BY SEQ4()) - 1 FROM TABLE(GENERATOR(ROWCOUNT => 365))
    SELECT DATE '2025-01-01' + CAST(range AS INTEGER) AS datum FROM range(365)
), holidays AS (
    SELECT CAST(satz->>'date' AS DATE) AS datum, satz->>'localName' AS feiertag  -- Snowflake: satz:date::DATE
    FROM raw_referenz.feiertag WHERE CAST(satz->>'global' AS BOOLEAN)
)
SELECT year(d.datum) * 10000 + month(d.datum) * 100 + day(d.datum) AS datum_sid,
       d.datum, year(d.datum) AS jahr, quarter(d.datum) AS quartal, month(d.datum) AS monat,
       isodow(d.datum) AS wochentag,                                   -- Snowflake: DAYOFWEEKISO
       isodow(d.datum) >= 6 AS ist_wochenende,
       h.datum IS NOT NULL AS ist_feiertag_ch, h.feiertag
FROM days d LEFT JOIN holidays h ON h.datum = d.datum;
CREATE SEQUENCE mart.seq_kanal START 1;
CREATE TABLE mart.dim_kanal (kanal_sid INTEGER DEFAULT nextval('mart.seq_kanal'), kanal_id VARCHAR,
                             gefuehrt_von VARCHAR, bezeichnung VARCHAR);
MERGE INTO mart.dim_kanal t
USING (SELECT -1 AS kanal_sid, 'UNBEKANNT' AS kanal_id, 'UNBEKANNT' AS gefuehrt_von, 'UNBEKANNT' AS bezeichnung) s
ON t.kanal_sid = s.kanal_sid
WHEN NOT MATCHED THEN INSERT (kanal_sid, kanal_id, gefuehrt_von, bezeichnung)
    VALUES (s.kanal_sid, s.kanal_id, s.gefuehrt_von, s.bezeichnung);
MERGE INTO mart.dim_kanal t
USING (SELECT kanal_id, gefuehrt_von, bezeichnung FROM raw_referenz.kanal) s
ON t.kanal_id = s.kanal_id
WHEN MATCHED THEN UPDATE SET gefuehrt_von = s.gefuehrt_von, bezeichnung = s.bezeichnung
WHEN NOT MATCHED THEN INSERT (kanal_id, gefuehrt_von, bezeichnung) VALUES (s.kanal_id, s.gefuehrt_von, s.bezeichnung)
""")
check("dim_datum, Sätze", one(con, "SELECT count(*) FROM mart.dim_datum"), 365)
check("dim_datum, landesweite Feiertage", one(con, "SELECT count(*) FROM mart.dim_datum WHERE ist_feiertag_ch"), 4)
check("Feiertage CH in der Quelle, Einträge", one(con, "SELECT count(*) FROM raw_referenz.feiertag"), 33)
check("dim_kanal, Sätze mit Platzhalter", one(con, "SELECT count(*) FROM mart.dim_kanal"), 8)
check("dim_kanal, Bezeichnungen ohne Platzhalter",
      one(con, "SELECT count(DISTINCT bezeichnung) FROM mart.dim_kanal WHERE kanal_sid > 0"), 6)

# ==========================================================================
# Sprint 1: Raw Layer (sql/10_raw)
# ==========================================================================
print("\nSprint 1, Raw Layer")
# Team A: Shop und CRM
order_files = files(paths.SHOP_ORDERS, "bestellung_*.csv")
check("Tagesdateien bestellung in der Landing Zone", len(order_files), 365)
non_empty = [p for p in order_files if p.stat().st_size > 0]
check("Tagesdateien bestellung mit Inhalt", len(non_empty), 364)
check("leere Tagesdatei", [p.name for p in order_files if p.stat().st_size == 0],
      ["bestellung_2025-02-12.csv"])
# Snowflake: COPY INTO lädt aus der leeren Datei keine Zeile; read_csv kann sie nicht lesen
raw_csv("raw_shop.bestellung", non_empty)
raw_csv("raw_shop.bestellposition", files(paths.SHOP_ORDER_LINES, "bestellposition_*.csv"))
raw_csv("raw_crm.kunde", files(paths.CRM, "kunde_*.csv.gz"))
# wie in Snowflake: ALTER ist dort ein reserviertes Wort, die Spalte heisst alter_jahre
con.execute('ALTER TABLE raw_crm.kunde RENAME COLUMN "alter" TO alter_jahre')
check("raw_shop.bestellung", one(con, "SELECT count(*) FROM raw_shop.bestellung"), 58110)
check("raw_shop.bestellposition", one(con, "SELECT count(*) FROM raw_shop.bestellposition"), 84310)
check("raw_crm.kunde", one(con, "SELECT count(*) FROM raw_crm.kunde"), 262878)
check("raw_crm.kunde je Vollabzug", rows(con, """
    SELECT count(*) FROM raw_crm.kunde GROUP BY quelldatei ORDER BY quelldatei"""),
      [(81232,), (87564,), (94082,)])

# Aufgabe 2.2 an der Testtabelle qualitaet.zweiter_lauf_x. Snowflake führt je Tabelle
# Load-Metadaten und lädt mit COPY INTO nur Dateien, die darin fehlen; DuckDB kennt sie
# nicht, deshalb hier als Menge der geladenen Dateien je Tabelle nachgebildet.
order_file_rows = dict(rows(con, "SELECT quelldatei, count(*) FROM raw_shop.bestellung GROUP BY 1"))


def copy_into(table: dict, force: bool = False) -> int:
    """COPY INTO mit Load-Metadaten; table = {'rows': Zeilen, 'loaded': geladene Dateien}."""
    new_files = [f for f in order_file_rows if force or f not in table["loaded"]]
    table["rows"] += sum(order_file_rows[f] for f in new_files)
    table["loaded"].update(new_files)
    return table["rows"]


test_table = {"rows": 0, "loaded": set()}               # CREATE TABLE IF NOT EXISTS
first_run = copy_into(test_table)
step_1 = copy_into(test_table)                           # Datei noch einmal
test_table = {"rows": 0, "loaded": set()}               # CREATE OR REPLACE: neue Tabelle
step_2 = copy_into(test_table)
step_3 = copy_into(test_table, force=True)               # nur COPY, mit FORCE = TRUE
check("Aufgabe 2.2: erster Lauf, Schritt 1, 2, 3", [first_run, step_1, step_2, step_3],
      [58110, 58110, 58110, 116220])
clone = {"rows": first_run, "loaded": set()}            # CLONE: Zeilen ja, Load-Metadaten nein
check("Aufgabe 2.2: Clone statt Testtabelle, Schritt 1", copy_into(clone), 116220)
# Team B: PIM; der Event Stream folgt weiter unten in vier Lieferstufen
raw_csv("raw_pim.artikel", [paths.PIM / "artikel.csv"])
raw_csv("raw_pim.preishistorie", [paths.PIM / "preishistorie.csv"])
check("raw_pim.artikel", one(con, "SELECT count(*) FROM raw_pim.artikel"), 29120)
check("raw_pim.preishistorie", one(con, "SELECT count(*) FROM raw_pim.preishistorie"), 49429)
# Team C: Lagerverwaltung
raw_csv("raw_lager.bestand", files(paths.STOCK, "bestand_*.csv.gz"))
raw_csv("raw_lager.lager", [paths.REFERENCE / "lager.csv"])
check("raw_lager.bestand", one(con, "SELECT count(*) FROM raw_lager.bestand"), 1782501)
check("raw_lager.bestand, Monatsdateien", one(con, "SELECT count(DISTINCT quelldatei) FROM raw_lager.bestand"), 12)
check("raw_lager.lager", one(con, "SELECT count(*) FROM raw_lager.lager"), 10)
# Team D: Retourenportal, die Codeliste ist Latin-1
raw_csv("raw_retoure.retoure", [paths.RETURNS / "retoure.csv"])
raw_csv("raw_retoure.retourengrund", [paths.REFERENCE / "retourengrund.csv"], latin1=True)
check("raw_retoure.retoure", one(con, "SELECT count(*) FROM raw_retoure.retoure"), 8581)
check("raw_retoure.retourengrund", one(con, "SELECT count(*) FROM raw_retoure.retourengrund"), 6)
check("Umlaut in G1 korrekt gelesen",
      one(con, "SELECT bezeichnung FROM raw_retoure.retourengrund WHERE grund_id = 'G1'"),
      "Gr\u00f6\u00dfe passt nicht")  # Umlaut und Eszett wie in der Quelle
try:
    con.execute(f"SELECT * FROM read_csv('{paths.REFERENCE / 'retourengrund.csv'}', delim=';', "
                "header=true, encoding='utf-8')").fetchall()
    latin1_as_utf8 = "liest ohne Fehler"
except duckdb.Error:
    latin1_as_utf8 = "bricht ab"
check("retourengrund.csv als UTF-8 gelesen", latin1_as_utf8, "bricht ab")

# Besonderheiten in RAW belegen (Review 1)
check("Positionen ohne gültige Bestellung", one(con, """
    SELECT count(*) FROM raw_shop.bestellposition p
    WHERE NOT EXISTS (SELECT 1 FROM raw_shop.bestellung b WHERE b.bestell_id = p.bestell_id)"""), 141)
check("davon gesetzt (Bestellnummer B99...)", one(con, """
    SELECT count(*) FROM raw_shop.bestellposition p
    WHERE p.bestell_id LIKE 'B99%'
      AND NOT EXISTS (SELECT 1 FROM raw_shop.bestellung b WHERE b.bestell_id = p.bestell_id)"""), 18)
check("davon Folge der leeren Datei vom 12.2.", one(con, """
    SELECT count(*) FROM raw_shop.bestellposition p
    WHERE p.bestell_id NOT LIKE 'B99%' AND p.quelldatei LIKE '%2025-02-12%'
      AND NOT EXISTS (SELECT 1 FROM raw_shop.bestellung b WHERE b.bestell_id = p.bestell_id)"""), 123)
check("Positionen mit Dezimalkomma", one(con, "SELECT count(*) FROM raw_shop.bestellposition WHERE einzelpreis LIKE '%,%'"), 12)
check("Positionen mit Menge 0", one(con, "SELECT count(*) FROM raw_shop.bestellposition WHERE menge = '0'"), 6)
check("Bestellungen ohne Status", one(con, "SELECT count(*) FROM raw_shop.bestellung WHERE status IS NULL"), 25)
check("Kundendubletten je Vollabzug", rows(con, """
    SELECT count(*) - count(DISTINCT kunde_id) FROM raw_crm.kunde GROUP BY quelldatei ORDER BY quelldatei"""),
      [(37,), (38,), (39,)])
check("Artikel ohne Kategorie", one(con, "SELECT count(*) FROM raw_pim.artikel WHERE kategorie IS NULL"), 60)
check("Artikel mit mehr als einem Preisstand", one(con, """
    SELECT count(*) FROM (SELECT artikel_id FROM raw_pim.preishistorie GROUP BY 1 HAVING count(*) > 1)"""), 16014)
check("Lagertage mit Daten", one(con, "SELECT count(DISTINCT datum) FROM raw_lager.bestand"), 357)
check("Artikel im Kernsortiment", one(con, "SELECT count(DISTINCT artikel_id) FROM raw_lager.bestand"), 4993)
check("Retouren ohne gültigen Bestellbezug", one(con, """
    SELECT count(*) FROM raw_retoure.retoure r
    WHERE NOT EXISTS (SELECT 1 FROM raw_shop.bestellung b WHERE b.bestell_id = r.bestell_id)"""), 53)
check("Kanal im Shop, Zählung je Rohwert", rows(con, """
    SELECT kanal, count(*) FROM raw_shop.bestellung GROUP BY 1 ORDER BY 2 DESC"""),
      [("Search", 40947), ("Organic", 8702), ("Facebook", 3318), ("Email", 2811), ("Display", 2332)])

# ==========================================================================
# Sprint 2a: Core Layer der Batch-Quellen (sql/20_core)
# ==========================================================================
print("\nSprint 2a, Core Layer")
run(con, """
-- Team A: Bestellung; Timestamps in UTC, Datum in Europe/Zurich (lokal geliefert)
CREATE TABLE core.bestellung AS
SELECT bestell_id,
       kunde_id,
       CAST(bestelldatum AS TIMESTAMP)                                   AS bestelldatum,
       convert_timezone('Europe/Zurich', 'UTC', CAST(bestelldatum AS TIMESTAMP)) AS bestellzeit_utc,
       CAST(CAST(bestelldatum AS TIMESTAMP) AS DATE)                     AS bestelltag,
       status,
       coalesce(status = 'storniert', FALSE)                             AS ist_storniert,
       kanal,
       CAST(anzahl_artikel AS INTEGER)                                   AS anzahl_artikel,
       quelldatei
FROM raw_shop.bestellung;
-- Team A: Positionen; Komma korrigieren, nicht verwerfen
CREATE TABLE core.bestellposition AS
SELECT p.bestell_id,
       CAST(p.position_nr AS INTEGER)                                    AS position_nr,
       p.artikel_id,
       CAST(p.menge AS INTEGER)                                          AS menge,
       CAST(replace(p.einzelpreis, ',', '.') AS DECIMAL(10, 2))          AS einzelpreis,
       p.einzelpreis LIKE '%,%'                                          AS hatte_komma,
       CAST(p.menge AS INTEGER) * CAST(replace(p.einzelpreis, ',', '.') AS DECIMAL(10, 2)) AS umsatz,
       p.status,
       b.bestell_id IS NOT NULL                                          AS hat_bestellung,
       b.bestell_id IS NOT NULL AND NOT b.ist_storniert                  AS ist_gueltig,
       p.quelldatei
FROM raw_shop.bestellposition p
LEFT JOIN core.bestellung b ON b.bestell_id = p.bestell_id;
-- Team A: Kundenabzüge; Dubletten (Name in Grossbuchstaben) entfernen, 'nan' ist kein Ort,
-- Länderschreibweisen vereinheitlichen
CREATE TABLE core.kunde_abzug AS
SELECT kunde_id,
       CAST(regexp_extract(quelldatei, '[0-9]{4}-[0-9]{2}-[0-9]{2}') AS DATE) AS abzug_am,  -- Snowflake: REGEXP_SUBSTR
       name,
       email,
       CAST(alter_jahre AS INTEGER)                                      AS alter_jahre,
       geschlecht,
       nullif(ort, 'nan')                                                AS ort,
       plz,
       region,
       CASE land WHEN 'Deutschland' THEN 'Germany' WHEN 'España' THEN 'Spain' ELSE land END AS land,
       akquisitionskanal,
       segment,
       CAST(erfasst_am AS DATE)                                          AS erfasst_am,
       quelldatei
FROM raw_crm.kunde
QUALIFY row_number() OVER (PARTITION BY quelldatei, kunde_id
                           ORDER BY iff(name = upper(name), 1, 0), name) = 1;
-- Team B: Artikelstamm und Preishistorie typisieren
CREATE TABLE core.artikel AS
SELECT artikel_id, bezeichnung, marke, kategorie, abteilung,
       CAST(listenpreis AS DECIMAL(10, 2))    AS listenpreis,
       CAST(einstandspreis AS DECIMAL(12, 4)) AS einstandspreis,
       sku, lager_id
FROM raw_pim.artikel;
CREATE TABLE core.preishistorie AS
SELECT artikel_id, CAST(gueltig_ab AS DATE) AS gueltig_ab, CAST(listenpreis AS DECIMAL(10, 2)) AS listenpreis
FROM raw_pim.preishistorie;
-- Team C: Bestand typisieren, fehlende Tage kennzeichnen
CREATE TABLE core.bestand AS
SELECT CAST(datum AS DATE) AS datum, artikel_id, lager_id, CAST(bestand AS INTEGER) AS bestand, quelldatei
FROM raw_lager.bestand;
CREATE TABLE core.bestand_tag AS
SELECT d.datum, count(b.datum) AS zeilen, count(b.datum) = 0 AS ist_fehlend
FROM mart.dim_datum d LEFT JOIN core.bestand b ON b.datum = d.datum
GROUP BY d.datum;
CREATE TABLE core.lager AS
SELECT lager_id, bezeichnung, CAST(breitengrad AS DECIMAL(9, 6)) AS breitengrad,
       CAST(laengengrad AS DECIMAL(9, 6)) AS laengengrad
FROM raw_lager.lager;
-- Team D: Retouren typisieren, fehlenden Bestellbezug und Ladeschnitt kennzeichnen
CREATE TABLE core.retoure AS
SELECT r.retoure_id, r.bestell_id, r.kunde_id, r.artikel_id,
       CAST(r.menge AS INTEGER)              AS menge,
       r.grund_id, r.lager_id,
       CAST(r.retourdatum AS DATE)           AS retourdatum,
       CAST(r.retourwert AS DECIMAL(12, 2))  AS retourwert,
       b.bestell_id IS NULL                  AS ist_ohne_bestellbezug,
       CAST(r.retourdatum AS DATE) >= DATE '2026-01-01' AS ist_nach_ladeschnitt
FROM raw_retoure.retoure r
LEFT JOIN (SELECT DISTINCT bestell_id FROM raw_shop.bestellung) b ON b.bestell_id = r.bestell_id;
CREATE TABLE core.retourengrund AS
SELECT grund_id, bezeichnung, obergruppe FROM raw_retoure.retourengrund
""")
check("core.bestellung", one(con, "SELECT count(*) FROM core.bestellung"), 58110)
check("core.bestellung, Business Key eindeutig",
      one(con, "SELECT count(*) - count(DISTINCT bestell_id) FROM core.bestellung"), 0)
check("davon storniert", one(con, "SELECT count(*) FROM core.bestellung WHERE ist_storniert"), 8657)
check("davon ohne Status", one(con, "SELECT count(*) FROM core.bestellung WHERE status IS NULL"), 25)
check("core.bestellposition", one(con, "SELECT count(*) FROM core.bestellposition"), 84310)
check("davon ohne Bestellung", one(con, "SELECT count(*) FROM core.bestellposition WHERE NOT hat_bestellung"), 141)
check("davon gültig", one(con, "SELECT count(*) FROM core.bestellposition WHERE ist_gueltig"), 71633)
check("Umsatz gültiger Positionen", one(con, "SELECT sum(umsatz) FROM core.bestellposition WHERE ist_gueltig"),
      4299423.38)
check("Umsatz einschliesslich Stornierungen",
      one(con, "SELECT sum(umsatz) FROM core.bestellposition WHERE hat_bestellung"), 5039685.59)
check("Umsatz, Komma-Zeilen verworfen statt korrigiert",
      one(con, "SELECT sum(umsatz) FROM core.bestellposition WHERE ist_gueltig AND NOT hatte_komma"), 4298437.86)
check("Bestellungen nach Mitternacht lokal, die in UTC auf den Vortag fallen", one(con, """
    SELECT count(*) FROM core.bestellung WHERE CAST(bestellzeit_utc AS DATE) < bestelltag"""), 4760)
check("core.kunde_abzug", one(con, "SELECT count(*) FROM core.kunde_abzug"), 262764)
check("Kunden", one(con, "SELECT count(DISTINCT kunde_id) FROM core.kunde_abzug"), 94043)
check("core.kunde_abzug, Grain eindeutig",
      one(con, "SELECT count(*) - count(DISTINCT (kunde_id, abzug_am)) FROM core.kunde_abzug"), 0)
check("Abzugszeilen ohne Ort (leer oder 'nan')", one(con, "SELECT count(*) FROM core.kunde_abzug WHERE ort IS NULL"), 2727)
check("Länder nach Vereinheitlichung", one(con, "SELECT count(DISTINCT land) FROM core.kunde_abzug"), 14)
check("Bestellungen mit Kundennummer ohne Stammsatz", one(con, """
    SELECT count(*) FROM core.bestellung b
    WHERE NOT EXISTS (SELECT 1 FROM core.kunde_abzug k WHERE k.kunde_id = b.kunde_id)"""), 1495)
check("davon gesetzt (K9...)", one(con, """
    SELECT count(*) FROM core.bestellung b
    WHERE NOT EXISTS (SELECT 1 FROM core.kunde_abzug k WHERE k.kunde_id = b.kunde_id)
      AND b.kunde_id LIKE 'K9%'"""), 30)
check("core.artikel", one(con, "SELECT count(*) FROM core.artikel"), 29120)
check("core.preishistorie", one(con, "SELECT count(*) FROM core.preishistorie"), 49429)
check("erster Preisstand je Artikel am 1.1.2025", one(con, """
    SELECT count(*) FROM (SELECT artikel_id, min(gueltig_ab) AS first_day FROM core.preishistorie GROUP BY 1)
    WHERE first_day <> DATE '2025-01-01'"""), 0)
check("core.bestand", one(con, "SELECT count(*) FROM core.bestand"), 1782501)
check("fehlende Lagertage", rows(con, "SELECT strftime(datum, '%d.%m.') FROM core.bestand_tag WHERE ist_fehlend ORDER BY datum"),
      [("03.02.",), ("04.02.",), ("17.03.",), ("06.04.",), ("20.07.",), ("09.09.",), ("24.11.",), ("08.12.",)])
check("core.retoure", one(con, "SELECT count(*) FROM core.retoure"), 8581)
check("Retouren ohne Bestellbezug", one(con, "SELECT count(*) FROM core.retoure WHERE ist_ohne_bestellbezug"), 53)
check("Retouren nach dem Ladeschnitt", one(con, "SELECT count(*) FROM core.retoure WHERE ist_nach_ladeschnitt"), 224)

# ==========================================================================
# Event Stream: vier Lieferstufen, CORE je Stufe nachgeführt (Team B)
# ==========================================================================
print("\nEvent Stream, Lieferstufen")
run(con, """
CREATE TABLE raw_web.event (satz JSON, quelldatei VARCHAR, zeilennummer BIGINT, geladen_am TIMESTAMP);
CREATE TABLE core.event (
    event_id VARCHAR, besucher_id VARCHAR, kunde_id VARCHAR, sitzung_id VARCHAR,
    zeitpunkt_utc TIMESTAMP, datum DATE, ist_vor_ladeschnitt BOOLEAN, typ VARCHAR,
    artikel_id VARCHAR, kanal VARCHAR, quelldatei VARCHAR, geladen_am TIMESTAMP)
""")
# Sessions nach der 30-Minuten-Regel; Snowflake: DATEDIFF('second', ...) gleich
run(con, """
CREATE VIEW core.event_sitzung AS
WITH gaps AS (
    SELECT event_id, besucher_id, zeitpunkt_utc, ist_vor_ladeschnitt,
           iff(datediff('second', lag(zeitpunkt_utc) OVER visitor, zeitpunkt_utc) <= 1800, 0, 1) AS new_session
    FROM core.event
    WINDOW visitor AS (PARTITION BY besucher_id ORDER BY zeitpunkt_utc, event_id)
)
SELECT event_id, ist_vor_ladeschnitt, new_session,
       besucher_id || '-' || sum(new_session) OVER (PARTITION BY besucher_id ORDER BY zeitpunkt_utc, event_id
                                                    ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS sitzung_abgeleitet
FROM gaps
""")

# Ladeschnitt in Europe/Zurich (Festlegung) und zur Gegenprobe in UTC (KONTROLLWERTE.md)
CUT_ZURICH = "convert_timezone('UTC', 'Europe/Zurich', zeitpunkt_utc) < TIMESTAMP '2026-01-01 00:00:00'"
CUT_UTC = "zeitpunkt_utc < TIMESTAMP '2026-01-01 00:00:00'"


def load_stage(file_list: list[Path], loaded: str) -> None:
    """Landen (COPY INTO) und CORE nachführen (MERGE aus dem STREAM)."""
    stamp = f"{COURSE_DAY} {loaded}"
    con.execute(f"""
        INSERT INTO raw_web.event
        SELECT json, replace(filename, '{DATA}/', ''), row_number() OVER (PARTITION BY filename),
               TIMESTAMP '{stamp}'
        FROM read_json_objects({sql_list(file_list)}, format = 'newline_delimited', filename = true)""")
    # STREAM raw_web.event_neu: in DuckDB die Zeilen dieses Ladelaufs
    con.execute(f"""
        MERGE INTO core.event t
        USING (
            WITH new_rows AS (
                SELECT satz->>'event_id'                     AS event_id,     -- Snowflake: satz:event_id::VARCHAR
                       satz->>'besucher_id'                  AS besucher_id,
                       nullif(satz->>'kunde_id', '')         AS kunde_id,
                       satz->>'sitzung_id'                   AS sitzung_id,
                       strptime(satz->>'zeitpunkt_utc', '%Y-%m-%dT%H:%M:%SZ') AS zeitpunkt_utc,
                       satz->>'typ'                          AS typ,
                       nullif(satz->>'artikel_id', '')       AS artikel_id,
                       satz->>'kanal'                        AS kanal,
                       quelldatei, zeilennummer, geladen_am
                FROM raw_web.event
                WHERE geladen_am = TIMESTAMP '{stamp}'
            )
            SELECT *, CAST(convert_timezone('UTC', 'Europe/Zurich', zeitpunkt_utc) AS DATE) AS datum,
                   {CUT_ZURICH} AS ist_vor_ladeschnitt
            FROM new_rows
            QUALIFY row_number() OVER (PARTITION BY event_id ORDER BY geladen_am, quelldatei, zeilennummer) = 1
        ) s
        ON t.event_id = s.event_id
        WHEN NOT MATCHED THEN INSERT
            (event_id, besucher_id, kunde_id, sitzung_id, zeitpunkt_utc, datum, ist_vor_ladeschnitt,
             typ, artikel_id, kanal, quelldatei, geladen_am)
        VALUES (s.event_id, s.besucher_id, s.kunde_id, s.sitzung_id, s.zeitpunkt_utc, s.datum,
                s.ist_vor_ladeschnitt, s.typ, s.artikel_id, s.kanal, s.quelldatei, s.geladen_am)""")


def stage_figures(cut: str) -> tuple:
    return con.execute(f"""
        SELECT (SELECT count(*) FROM raw_web.event),
               (SELECT count(*) FROM core.event),
               (SELECT count(*) FROM core.event WHERE {cut}),
               (SELECT count(*) FROM core.event WHERE {cut} AND typ = 'ansicht'),
               (SELECT sum(s.new_session) FROM core.event_sitzung s JOIN core.event e USING (event_id)
                 WHERE {cut.replace('zeitpunkt_utc', 'e.zeitpunkt_utc')}),
               (SELECT count(DISTINCT sitzung_id) FROM core.event WHERE {cut})""").fetchone()


stages = [
    ("Erstlieferung 10.00", files(paths.WEB / "erstlieferung", "events_*.jsonl.gz"), "10:00"),
    ("Nachlieferung 1, 10.30", [paths.WEB / "nachlieferung_1.jsonl.gz"], "10:30"),
    ("Nachlieferung 2, 12.30", [paths.WEB / "nachlieferung_2.jsonl.gz"], "12:30"),
    ("Nachlieferung 3, 14.30", [paths.WEB / "nachlieferung_3.jsonl.gz"], "14:30"),
]
expected_zurich = [
    (818607, 818607, 818515, 256220, 205672, 183740),
    (822587, 822067, 821915, 257283, 205794, 183849),
    (826457, 825447, 825215, 258302, 205941, 183951),
    (830157, 828657, 828315, 259269, 206073, 184048),
]
expected_utc = [   # KONTROLLWERTE.md, Abschnitt 4
    (818607, 818607, 818607, 256246, 205688, 183753),
    (822587, 822067, 822007, 257309, 205810, 183862),
    (826457, 825447, 825307, 258328, 205957, 183964),
    (830157, 828657, 828407, 259295, 206089, 184061),
]
check("Micro-Batches der Erstlieferung", len(stages[0][1]), 73)
FACT_RUNS: dict[str, tuple] = {}


def fact_view_source(cut: str, date_expr: str) -> str:
    """Quelle für fakt_ansicht: Ansichten bis zum Ladeschnitt, je Grain verdichtet."""
    return f"""
        SELECT d.datum_sid,
               e.besucher_id,
               coalesce(a.artikel_sid, -1) AS artikel_sid,
               coalesce(c.kanal_sid, -1)   AS kanal_sid,
               coalesce(k.kunde_sid, iff(e.kunde_id IS NULL, -2, -1)) AS kunde_sid,
               count(*)                    AS ansichten
        FROM (SELECT *, {date_expr} AS fact_day FROM core.event) e
        JOIN mart.dim_datum d       ON d.datum = e.fact_day
        LEFT JOIN mart.dim_artikel a ON a.artikel_id = e.artikel_id
                                    AND e.fact_day >= a.gueltig_ab AND e.fact_day < a.gueltig_bis
        LEFT JOIN mart.dim_kanal c   ON c.kanal_id = e.kanal
        LEFT JOIN mart.dim_kunde k   ON k.kunde_id = e.kunde_id
                                    AND e.fact_day >= k.gueltig_ab AND e.fact_day < k.gueltig_bis
        WHERE e.typ = 'ansicht' AND {cut}
        GROUP BY 1, 2, 3, 4, 5"""


def merge_fact_view(table: str, cut: str, date_expr: str) -> None:
    """Ladelauf fakt_ansicht: MERGE auf dem Grain, beliebig oft wiederholbar."""
    con.execute(f"""
        MERGE INTO {table} f
        USING ({fact_view_source(cut, date_expr)}) q
           ON f.datum_sid = q.datum_sid AND f.besucher_id = q.besucher_id
          AND f.artikel_sid = q.artikel_sid AND f.kanal_sid = q.kanal_sid
        WHEN MATCHED AND (f.ansichten <> q.ansichten OR f.kunde_sid <> q.kunde_sid)
             THEN UPDATE SET ansichten = q.ansichten, kunde_sid = q.kunde_sid
        WHEN NOT MATCHED THEN INSERT (datum_sid, besucher_id, artikel_sid, kanal_sid, kunde_sid, ansichten)
             VALUES (q.datum_sid, q.besucher_id, q.artikel_sid, q.kanal_sid, q.kunde_sid, q.ansichten)""")


# Die Lieferstufen laufen erst, wenn die Dimensionen stehen (Sprint 2b);
# deshalb folgen hier zuerst die Dimensionen und dann die Stufen.

# ==========================================================================
# Sprint 2b: Dimensionen (sql/30_mart)
# ==========================================================================
print("\nSprint 2b, Dimensionen")
run(con, """
CREATE SEQUENCE mart.seq_kunde START 1;
CREATE TABLE mart.dim_kunde (
    kunde_sid INTEGER DEFAULT nextval('mart.seq_kunde'), kunde_id VARCHAR, geschlecht VARCHAR,
    alter_jahre INTEGER, ort VARCHAR, region VARCHAR, land VARCHAR, akquisitionskanal VARCHAR,
    segment VARCHAR, erfasst_am DATE, gueltig_ab DATE, gueltig_bis DATE, ist_aktuell BOOLEAN);
CREATE SEQUENCE mart.seq_artikel START 1;
CREATE TABLE mart.dim_artikel (
    artikel_sid INTEGER DEFAULT nextval('mart.seq_artikel'), artikel_id VARCHAR, bezeichnung VARCHAR,
    marke VARCHAR, kategorie VARCHAR, abteilung VARCHAR, listenpreis DECIMAL(10, 2),
    gueltig_ab DATE, gueltig_bis DATE, ist_aktuell BOOLEAN);
CREATE SEQUENCE mart.seq_lager START 1;
CREATE TABLE mart.dim_lager (lager_sid INTEGER DEFAULT nextval('mart.seq_lager'), lager_id VARCHAR,
                             bezeichnung VARCHAR, breitengrad DECIMAL(9, 6), laengengrad DECIMAL(9, 6));
CREATE SEQUENCE mart.seq_grund START 1;
CREATE TABLE mart.dim_grund (grund_sid INTEGER DEFAULT nextval('mart.seq_grund'), grund_id VARCHAR,
                             bezeichnung VARCHAR, obergruppe VARCHAR)
""")
DIMENSIONS = """
-- Team A: dim_kunde; Type 2 für segment, übrige Attribute Type 1 (letzter bekannter Wert)
MERGE INTO mart.dim_kunde t
USING (SELECT -1 AS kunde_sid, 'UNBEKANNT' AS kunde_id, 'UNBEKANNT' AS segment
       UNION ALL
       SELECT -2, 'NICHT_ANGEMELDET', 'NICHT_ANGEMELDET') s
ON t.kunde_sid = s.kunde_sid
WHEN NOT MATCHED THEN INSERT (kunde_sid, kunde_id, segment, gueltig_ab, gueltig_bis, ist_aktuell)
    VALUES (s.kunde_sid, s.kunde_id, s.segment, DATE '1900-01-01', DATE '9999-12-31', TRUE);
MERGE INTO mart.dim_kunde t
USING (
    WITH snapshots AS (
        SELECT *, lag(segment) OVER (PARTITION BY kunde_id ORDER BY abzug_am) AS previous_segment,
               row_number() OVER (PARTITION BY kunde_id ORDER BY abzug_am) AS snapshot_no
        FROM core.kunde_abzug
    ), versions AS (
        -- neue Version nur, wenn sich segment ändert; die erste gilt ab erfasst_am
        SELECT kunde_id, segment, iff(snapshot_no = 1, erfasst_am, abzug_am) AS gueltig_ab
        FROM snapshots
        WHERE snapshot_no = 1 OR segment <> previous_segment
    ), latest AS (
        -- Type 1: Werte des letzten Abzugs; ein fehlender Ort überschreibt keinen bekannten
        SELECT kunde_id, geschlecht, alter_jahre, region, land, akquisitionskanal, erfasst_am,
               last_value(ort IGNORE NULLS) OVER (PARTITION BY kunde_id ORDER BY abzug_am
                   ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING) AS ort
        FROM core.kunde_abzug
        QUALIFY row_number() OVER (PARTITION BY kunde_id ORDER BY abzug_am DESC) = 1
    )
    SELECT v.kunde_id, l.geschlecht, l.alter_jahre, l.ort, l.region, l.land, l.akquisitionskanal,
           v.segment, l.erfasst_am, v.gueltig_ab,
           coalesce(lead(v.gueltig_ab) OVER (PARTITION BY v.kunde_id ORDER BY v.gueltig_ab),
                    DATE '9999-12-31') AS gueltig_bis,
           lead(v.gueltig_ab) OVER (PARTITION BY v.kunde_id ORDER BY v.gueltig_ab) IS NULL AS ist_aktuell
    FROM versions v JOIN latest l ON l.kunde_id = v.kunde_id
) s
ON t.kunde_id = s.kunde_id AND t.gueltig_ab = s.gueltig_ab
WHEN MATCHED THEN UPDATE SET
    geschlecht = s.geschlecht, alter_jahre = s.alter_jahre, ort = s.ort, region = s.region, land = s.land,
    akquisitionskanal = s.akquisitionskanal, erfasst_am = s.erfasst_am,
    gueltig_bis = s.gueltig_bis, ist_aktuell = s.ist_aktuell
WHEN NOT MATCHED THEN INSERT
    (kunde_id, geschlecht, alter_jahre, ort, region, land, akquisitionskanal, segment, erfasst_am,
     gueltig_ab, gueltig_bis, ist_aktuell)
VALUES (s.kunde_id, s.geschlecht, s.alter_jahre, s.ort, s.region, s.land, s.akquisitionskanal, s.segment,
        s.erfasst_am, s.gueltig_ab, s.gueltig_bis, s.ist_aktuell);
-- Team B: dim_artikel; Type 2 für listenpreis aus der Preishistorie, Ende per lead()
MERGE INTO mart.dim_artikel t
USING (SELECT -1 AS artikel_sid, 'UNBEKANNT' AS artikel_id, 'UNBEKANNT' AS bezeichnung,
              'UNBEKANNT' AS marke, 'UNBEKANNT' AS kategorie, 'UNBEKANNT' AS abteilung) s
ON t.artikel_sid = s.artikel_sid
WHEN NOT MATCHED THEN INSERT (artikel_sid, artikel_id, bezeichnung, marke, kategorie, abteilung,
                              gueltig_ab, gueltig_bis, ist_aktuell)
    VALUES (s.artikel_sid, s.artikel_id, s.bezeichnung, s.marke, s.kategorie, s.abteilung,
            DATE '1900-01-01', DATE '9999-12-31', TRUE);
MERGE INTO mart.dim_artikel t
USING (
    WITH prices AS (
        SELECT artikel_id, gueltig_ab, listenpreis,
               lead(gueltig_ab) OVER (PARTITION BY artikel_id ORDER BY gueltig_ab) AS next_start
        FROM core.preishistorie
    )
    SELECT p.artikel_id, a.bezeichnung, a.marke, a.kategorie, a.abteilung, p.listenpreis, p.gueltig_ab,
           coalesce(p.next_start, DATE '9999-12-31') AS gueltig_bis,
           p.next_start IS NULL                      AS ist_aktuell
    FROM prices p JOIN core.artikel a ON a.artikel_id = p.artikel_id
) s
ON t.artikel_id = s.artikel_id AND t.gueltig_ab = s.gueltig_ab
WHEN MATCHED THEN UPDATE SET
    bezeichnung = s.bezeichnung, marke = s.marke, kategorie = s.kategorie, abteilung = s.abteilung,
    listenpreis = s.listenpreis, gueltig_bis = s.gueltig_bis, ist_aktuell = s.ist_aktuell
WHEN NOT MATCHED THEN INSERT
    (artikel_id, bezeichnung, marke, kategorie, abteilung, listenpreis, gueltig_ab, gueltig_bis, ist_aktuell)
VALUES (s.artikel_id, s.bezeichnung, s.marke, s.kategorie, s.abteilung, s.listenpreis, s.gueltig_ab,
        s.gueltig_bis, s.ist_aktuell);
-- Team C: dim_lager, ohne Historisierung
MERGE INTO mart.dim_lager t
USING (SELECT -1 AS lager_sid, 'UNBEKANNT' AS lager_id, 'UNBEKANNT' AS bezeichnung) s
ON t.lager_sid = s.lager_sid
WHEN NOT MATCHED THEN INSERT (lager_sid, lager_id, bezeichnung) VALUES (s.lager_sid, s.lager_id, s.bezeichnung);
MERGE INTO mart.dim_lager t
USING core.lager s
ON t.lager_id = s.lager_id
WHEN MATCHED THEN UPDATE SET bezeichnung = s.bezeichnung, breitengrad = s.breitengrad, laengengrad = s.laengengrad
WHEN NOT MATCHED THEN INSERT (lager_id, bezeichnung, breitengrad, laengengrad)
    VALUES (s.lager_id, s.bezeichnung, s.breitengrad, s.laengengrad);
-- Team D: dim_grund, ohne Historisierung
MERGE INTO mart.dim_grund t
USING (SELECT -1 AS grund_sid, 'UNBEKANNT' AS grund_id, 'UNBEKANNT' AS bezeichnung,
              'UNBEKANNT' AS obergruppe) s
ON t.grund_sid = s.grund_sid
WHEN NOT MATCHED THEN INSERT (grund_sid, grund_id, bezeichnung, obergruppe)
    VALUES (s.grund_sid, s.grund_id, s.bezeichnung, s.obergruppe);
MERGE INTO mart.dim_grund t
USING core.retourengrund s
ON t.grund_id = s.grund_id
WHEN MATCHED THEN UPDATE SET bezeichnung = s.bezeichnung, obergruppe = s.obergruppe
WHEN NOT MATCHED THEN INSERT (grund_id, bezeichnung, obergruppe) VALUES (s.grund_id, s.bezeichnung, s.obergruppe)
"""
run(con, DIMENSIONS)
DIM_KEYS = """
    SELECT (SELECT max(kunde_sid) FROM mart.dim_kunde) + (SELECT max(artikel_sid) FROM mart.dim_artikel)
         + (SELECT max(lager_sid) FROM mart.dim_lager) + (SELECT max(grund_sid) FROM mart.dim_grund),
           (SELECT count(*) FROM mart.dim_kunde) + (SELECT count(*) FROM mart.dim_artikel)
         + (SELECT count(*) FROM mart.dim_lager) + (SELECT count(*) FROM mart.dim_grund)"""
first_run = con.execute(DIM_KEYS).fetchone()
run(con, DIMENSIONS)
check("Dimensionen, zweiter Lauf: gleiche Sätze, keine neuen Surrogate Keys",
      con.execute(DIM_KEYS).fetchone(), first_run)
check("dim_kunde, Quelle des MERGE eindeutig je kunde_id und gueltig_ab", one(con, """
    SELECT count(*) - count(DISTINCT (kunde_id, gueltig_ab)) FROM mart.dim_kunde"""), 0)
check("dim_kunde, Sätze mit zwei Platzhaltern", one(con, "SELECT count(*) FROM mart.dim_kunde"), 116684)
check("dim_kunde, aktuelle Sätze", one(con, "SELECT count(*) FROM mart.dim_kunde WHERE ist_aktuell"), 94045)
check("dim_kunde, Segmentwechsel", one(con, "SELECT count(*) FROM mart.dim_kunde WHERE kunde_sid > 0") - 94043, 22639)
check("dim_kunde, aktuelle Sätze ohne bekannten Ort",
      one(con, "SELECT count(*) FROM mart.dim_kunde WHERE ist_aktuell AND kunde_sid > 0 AND ort IS NULL"), 902)
check("dim_artikel, Sätze mit Platzhalter", one(con, "SELECT count(*) FROM mart.dim_artikel"), 49430)
check("dim_artikel, aktuelle Sätze", one(con, "SELECT count(*) FROM mart.dim_artikel WHERE ist_aktuell"), 29121)
check("dim_artikel, abgeschlossene Sätze", one(con, "SELECT count(*) FROM mart.dim_artikel WHERE NOT ist_aktuell"), 20309)
check("dim_lager", one(con, "SELECT count(*) FROM mart.dim_lager"), 11)
check("dim_grund", one(con, "SELECT count(*) FROM mart.dim_grund"), 7)

# Aufgabe 4.2: Type 2 auch auf ort, jede Lücke zählt als Wechsel
check("Variante Type 2 auf segment und ort, Versionen ohne Platzhalter", one(con, """
    SELECT count(*) FROM (
        SELECT kunde_id, abzug_am,
               row_number() OVER w AS snapshot_no,
               lag(segment) OVER w AS previous_segment, lag(ort) OVER w AS previous_ort, segment, ort
        FROM core.kunde_abzug WINDOW w AS (PARTITION BY kunde_id ORDER BY abzug_am))
    WHERE snapshot_no = 1 OR segment <> previous_segment OR ort IS DISTINCT FROM previous_ort"""), 116917)
check("zusätzliche Versionen: Ort fehlt im früheren Abzug, im späteren Abzug", one(con, """
    SELECT (count(*) FILTER (WHERE previous_ort IS NULL), count(*) FILTER (WHERE ort IS NULL)) FROM (
        SELECT abzug_am, segment, ort, row_number() OVER w AS snapshot_no,
               lag(segment) OVER w AS previous_segment, lag(ort) OVER w AS previous_ort
        FROM core.kunde_abzug WINDOW w AS (PARTITION BY kunde_id ORDER BY abzug_am))
    WHERE snapshot_no > 1 AND segment = previous_segment AND ort IS DISTINCT FROM previous_ort"""), (120, 115))
check("davon Ortswechsel zwischen zwei bekannten Orten", one(con, """
    SELECT count(*) FROM (
        SELECT ort, lag(ort) OVER (PARTITION BY kunde_id ORDER BY abzug_am) AS previous_ort
        FROM core.kunde_abzug)
    WHERE ort <> previous_ort"""), 0)

# Vier Assertions je Type-2-Dimension (sql/40_qualitaet/scd2_assertions.sql)
for dim, key, sid in [("mart.dim_kunde", "kunde_id", "kunde_sid"), ("mart.dim_artikel", "artikel_id", "artikel_sid")]:
    check(f"{dim}: Surrogate Key eindeutig", one(con, f"SELECT count(*) - count(DISTINCT {sid}) FROM {dim}"), 0)
    check(f"{dim}: genau ein aktueller Satz je Business Key", one(con, f"""
        SELECT count(*) FROM (SELECT {key} FROM {dim} GROUP BY 1
                              HAVING count(*) FILTER (WHERE ist_aktuell) <> 1)"""), 0)
    check(f"{dim}: keine Überschneidung", one(con, f"""
        SELECT count(*) FROM {dim} a JOIN {dim} b
          ON a.{key} = b.{key} AND a.{sid} < b.{sid}
         AND a.gueltig_ab < b.gueltig_bis AND b.gueltig_ab < a.gueltig_bis"""), 0)
    check(f"{dim}: keine Lücke", one(con, f"""
        SELECT count(*) FROM (
            SELECT gueltig_bis, lead(gueltig_ab) OVER (PARTITION BY {key} ORDER BY gueltig_ab) AS next_start
            FROM {dim})
        WHERE next_start IS NOT NULL AND next_start <> gueltig_bis"""), 0)
    check(f"{dim}: kein leerer Zeitraum", one(con, f"SELECT count(*) FROM {dim} WHERE gueltig_ab >= gueltig_bis"), 0)

# ==========================================================================
# Sprint 3: Fact Tables (sql/30_mart)
# ==========================================================================
print("\nSprint 3, Fact Tables der Batch-Quellen")
run(con, """
-- Team A: fakt_bestellung, eine Zeile je gültige Bestellposition (wie Tag 7)
CREATE OR REPLACE TABLE mart.fakt_bestellung AS
SELECT d.datum_sid,
       coalesce(k.kunde_sid, -1)   AS kunde_sid,
       coalesce(a.artikel_sid, -1) AS artikel_sid,
       coalesce(c.kanal_sid, -1)   AS kanal_sid,
       p.bestell_id,
       p.position_nr,
       p.menge,
       p.umsatz
FROM core.bestellposition p
JOIN core.bestellung b       ON b.bestell_id = p.bestell_id
JOIN mart.dim_datum d        ON d.datum = b.bestelltag
LEFT JOIN mart.dim_kunde k   ON k.kunde_id = b.kunde_id AND b.bestelltag >= k.gueltig_ab AND b.bestelltag < k.gueltig_bis
LEFT JOIN mart.dim_artikel a ON a.artikel_id = p.artikel_id AND b.bestelltag >= a.gueltig_ab AND b.bestelltag < a.gueltig_bis
LEFT JOIN mart.dim_kanal c   ON c.kanal_id = b.kanal
WHERE p.ist_gueltig
  AND b.bestelltag < DATE '2026-01-01';
-- Team C: fakt_lagerbestand, Tagesbestand je Artikel und Lager (semi-additiv)
CREATE OR REPLACE TABLE mart.fakt_lagerbestand AS
SELECT d.datum_sid,
       coalesce(a.artikel_sid, -1) AS artikel_sid,
       coalesce(l.lager_sid, -1)   AS lager_sid,
       sum(b.bestand)              AS bestand
FROM core.bestand b
JOIN mart.dim_datum d        ON d.datum = b.datum
LEFT JOIN mart.dim_artikel a ON a.artikel_id = b.artikel_id AND b.datum >= a.gueltig_ab AND b.datum < a.gueltig_bis
LEFT JOIN mart.dim_lager l   ON l.lager_id = b.lager_id
WHERE b.datum < DATE '2026-01-01'
GROUP BY 1, 2, 3;
-- Team D: fakt_retoure, eine Zeile je Retoure bis zum Ladeschnitt
CREATE OR REPLACE TABLE mart.fakt_retoure AS
SELECT d.datum_sid,
       coalesce(k.kunde_sid, -1)   AS kunde_sid,
       coalesce(a.artikel_sid, -1) AS artikel_sid,
       coalesce(g.grund_sid, -1)   AS grund_sid,
       coalesce(l.lager_sid, -1)   AS lager_sid,
       r.retoure_id,
       r.bestell_id,
       r.menge,
       r.retourwert
FROM core.retoure r
JOIN mart.dim_datum d        ON d.datum = r.retourdatum
LEFT JOIN mart.dim_kunde k   ON k.kunde_id = r.kunde_id AND r.retourdatum >= k.gueltig_ab AND r.retourdatum < k.gueltig_bis
LEFT JOIN mart.dim_artikel a ON a.artikel_id = r.artikel_id AND r.retourdatum >= a.gueltig_ab AND r.retourdatum < a.gueltig_bis
LEFT JOIN mart.dim_grund g   ON g.grund_id = r.grund_id
LEFT JOIN mart.dim_lager l   ON l.lager_id = r.lager_id
WHERE r.retourdatum < DATE '2026-01-01'
""")
check("fakt_bestellung, Zeilen", one(con, "SELECT count(*) FROM mart.fakt_bestellung"), 71633)
check("fakt_bestellung, Summe umsatz", one(con, "SELECT sum(umsatz) FROM mart.fakt_bestellung"), 4299423.38)
check("fakt_bestellung, Summe menge", one(con, "SELECT sum(menge) FROM mart.fakt_bestellung"), 71627)
check("gröberer Grain (Tag, Kunde, Artikel, Kanal), Zeilen", one(con, """
    SELECT count(*) FROM (SELECT DISTINCT datum_sid, kunde_sid, artikel_sid, kanal_sid FROM mart.fakt_bestellung)"""),
      71632)
check("fakt_bestellung, Zeilen mit kunde_sid -1", one(con, "SELECT count(*) FROM mart.fakt_bestellung WHERE kunde_sid = -1"), 1902)
check("fakt_bestellung, Umsatz auf kunde_sid -1", one(con, "SELECT sum(umsatz) FROM mart.fakt_bestellung WHERE kunde_sid = -1"), 116831.80)
check("davon aus Bestellungen ohne Stammsatz", one(con, """
    SELECT count(*) FROM (
        SELECT p.bestell_id, p.position_nr
        FROM core.bestellposition p JOIN core.bestellung b ON b.bestell_id = p.bestell_id
        WHERE p.ist_gueltig
          AND NOT EXISTS (SELECT 1 FROM core.kunde_abzug k WHERE k.kunde_id = b.kunde_id))"""), 1902)
check("fakt_bestellung, Zeilen mit artikel_sid -1", one(con, "SELECT count(*) FROM mart.fakt_bestellung WHERE artikel_sid = -1"), 0)
check("fakt_bestellung, Zeilen mit kanal_sid -1", one(con, "SELECT count(*) FROM mart.fakt_bestellung WHERE kanal_sid = -1"), 0)
check("fakt_bestellung, Grain eindeutig", one(con, """
    SELECT count(*) - count(DISTINCT (bestell_id, position_nr)) FROM mart.fakt_bestellung"""), 0)
check("fakt_bestellung, Fan-out ohne Zeitraumbedingung, Summe umsatz", one(con, """
    SELECT sum(p.umsatz) FROM core.bestellposition p
    JOIN core.bestellung b ON b.bestell_id = p.bestell_id
    JOIN mart.dim_artikel a ON a.artikel_id = p.artikel_id
    WHERE p.ist_gueltig"""), 7348742.74)
check("fakt_bestellung, Fan-out, Zeilen statt 71'633 Positionen", one(con, """
    SELECT count(*) FROM core.bestellposition p
    JOIN core.bestellung b ON b.bestell_id = p.bestell_id
    JOIN mart.dim_artikel a ON a.artikel_id = p.artikel_id
    WHERE p.ist_gueltig"""), 121521)

check("fakt_lagerbestand, Zeilen", one(con, "SELECT count(*) FROM mart.fakt_lagerbestand"), 1782501)
check("fakt_lagerbestand, Grain eindeutig", one(con, """
    SELECT count(*) - count(DISTINCT (datum_sid, artikel_sid, lager_sid)) FROM mart.fakt_lagerbestand"""), 0)
check("fakt_lagerbestand, Zeilen mit -1", one(con, """
    SELECT count(*) FROM mart.fakt_lagerbestand WHERE artikel_sid = -1 OR lager_sid = -1"""), 0)
check("Bestand am Stichtag 31.12.2025", one(con, """
    SELECT sum(f.bestand) FROM mart.fakt_lagerbestand f JOIN mart.dim_datum d USING (datum_sid)
    WHERE d.datum = DATE '2025-12-31'"""), 79024)
check("fakt_lagerbestand, Summe über alle Zeilen (ohne Bedeutung)", one(con, "SELECT sum(bestand) FROM mart.fakt_lagerbestand"), 24827111)
check("Durchschnitt der Tagesbestände über 357 Tage", one(con, """
    SELECT round(avg(daily), 2) FROM (SELECT datum_sid, sum(bestand) AS daily FROM mart.fakt_lagerbestand GROUP BY 1)"""),
      69543.73)
check("dieselbe Summe durch 365 geteilt", one(con, "SELECT round(sum(bestand) / 365, 2) FROM mart.fakt_lagerbestand"), 68019.48)
check("Fortschreiben statt Kennzeichnen ergäbe Zeilen", 365 * 4993, 1822445)
check("Zeilen je Tag mit Daten: kleinste und grösste Zahl", rows(con, """
    SELECT min(n), max(n), count(*) FROM (SELECT datum, count(*) AS n FROM core.bestand GROUP BY datum)"""),
      [(4993, 4993, 357)])
check("fakt_lagerbestand, Fan-out: Zeilen, mehrfacher Grain, Stichtag", rows(con, """
    WITH fanned_out AS (
      SELECT d.datum_sid, d.datum, a.artikel_sid, b.lager_id, b.bestand
      FROM core.bestand b
      JOIN mart.dim_datum d ON d.datum = b.datum
      LEFT JOIN mart.dim_artikel a ON a.artikel_id = b.artikel_id)
    SELECT count(*), count(*) - count(DISTINCT (datum_sid, artikel_sid, lager_id)),
           sum(CASE WHEN datum = DATE '2025-12-31' THEN bestand ELSE 0 END)
    FROM fanned_out"""), [(3034143, 0, 134569)])
check("fakt_bestellung, Fan-out: überzählige Zeilen, Positionen mehrfach, zwei- und dreimal", rows(con, """
    WITH fanned_out AS (
      SELECT p.bestell_id, p.position_nr, count(*) AS n
      FROM core.bestellposition p JOIN core.bestellung b ON b.bestell_id = p.bestell_id
      JOIN mart.dim_artikel a ON a.artikel_id = p.artikel_id WHERE p.ist_gueltig
      GROUP BY 1, 2)
    SELECT sum(n) - count(*), count_if(n > 1), count_if(n = 2), count_if(n = 3) FROM fanned_out"""),
      [(49888, 39342, 28796, 10546)])

check("fakt_retoure, Zeilen", one(con, "SELECT count(*) FROM mart.fakt_retoure"), 8357)
check("fakt_retoure, Summe retourwert", one(con, "SELECT sum(retourwert) FROM mart.fakt_retoure"), 509254.25)
check("fakt_retoure, Grain eindeutig", one(con, """
    SELECT count(*) - count(DISTINCT retoure_id) FROM mart.fakt_retoure"""), 0)
check("fakt_retoure, Zeilen mit kunde_sid -1", one(con, "SELECT count(*) FROM mart.fakt_retoure WHERE kunde_sid = -1"), 158)
check("Retouren bis zum Ladeschnitt, Kundennummer ohne Stammsatz oder leer", one(con, """
    SELECT count(*) FROM core.retoure r
    WHERE NOT r.ist_nach_ladeschnitt
      AND NOT EXISTS (SELECT 1 FROM core.kunde_abzug k WHERE k.kunde_id = r.kunde_id)"""), 158)
check("Review 3, Meldung b: alle Retouren ohne Ladeschnitt, davon nach dem Ladeschnitt", rows(con, """
    SELECT count(*), CAST(sum(retourwert) AS DOUBLE), count_if(ist_nach_ladeschnitt),
           CAST(sum(CASE WHEN ist_nach_ladeschnitt THEN retourwert ELSE 0 END) AS DOUBLE)
    FROM core.retoure"""), [(8581, 523656.97, 224, 14402.72)])
check("fakt_retoure, Fan-out ohne Zeitraumbedingung", one(con, """
    SELECT sum(r.retourwert) FROM core.retoure r JOIN mart.dim_artikel a ON a.artikel_id = r.artikel_id
    WHERE r.retourdatum < DATE '2026-01-01'"""), 871075.48)

# ==========================================================================
# Event Stream: Lieferstufen, CORE je Stufe, fakt_ansicht in zwei Läufen (Team B)
# ==========================================================================
print("\nEvent Stream, Lieferstufen und fakt_ansicht")
con.execute("""CREATE TABLE mart.fakt_ansicht (datum_sid INTEGER, besucher_id VARCHAR, artikel_sid INTEGER,
                                               kanal_sid INTEGER, kunde_sid INTEGER, ansichten BIGINT)""")
con.execute("CREATE TABLE mart.fakt_ansicht_utc AS SELECT * FROM mart.fakt_ansicht")
ZURICH_DAY = "datum"
UTC_DAY = "CAST(zeitpunkt_utc AS DATE)"
INFERRED = """
    -- Inferred Members vor dem Ladelauf: je unbekannter artikel_id ein Satz
    INSERT INTO mart.dim_artikel
        (artikel_id, bezeichnung, marke, kategorie, abteilung, listenpreis, gueltig_ab, gueltig_bis,
         ist_aktuell, ist_inferred)
    SELECT e.artikel_id, 'unbekannt', 'unbekannt', 'unbekannt', 'unbekannt', NULL,
           DATE '2025-01-01', DATE '9999-12-31', TRUE, TRUE
    FROM (SELECT DISTINCT artikel_id FROM core.event WHERE artikel_id IS NOT NULL) e
    LEFT JOIN mart.dim_artikel d ON d.artikel_id = e.artikel_id
    WHERE d.artikel_id IS NULL"""
con.execute("ALTER TABLE mart.dim_artikel ADD COLUMN IF NOT EXISTS ist_inferred BOOLEAN DEFAULT FALSE")
for no, (label, file_list, loaded) in enumerate(stages):
    load_stage(file_list, loaded)
    check(f"{label}: RAW, CORE, im Geschäftsjahr, Ansichten, Sessions, Sessions laut Quelle",
          stage_figures(CUT_ZURICH), expected_zurich[no])
    check(f"{label}: dieselben Werte mit Ladeschnitt in UTC (KONTROLLWERTE.md)",
          stage_figures(CUT_UTC), expected_utc[no])
    if no == 2:
        # Sprint 3, Lauf 1 vor 14.30: zuerst Inferred Members, dann MERGE
        con.execute(INFERRED)
        check("Inferred Members angelegt", one(con, "SELECT count(*) FROM mart.dim_artikel WHERE ist_inferred"), 2)
        merge_fact_view("mart.fakt_ansicht", CUT_ZURICH, ZURICH_DAY)
        merge_fact_view("mart.fakt_ansicht_utc", CUT_UTC, UTC_DAY)
        FACT_RUNS["lauf1"] = rows(con, "SELECT besucher_id, datum_sid, artikel_sid, kanal_sid, ansichten FROM mart.fakt_ansicht")
        check("Lauf 1 vor 14.30: Zeilen, Summe ansichten",
              one(con, "SELECT (count(*), sum(ansichten)) FROM mart.fakt_ansicht"), (183753, 258302))
        check("Lauf 1, Gegenprobe UTC",
              one(con, "SELECT (count(*), sum(ansichten)) FROM mart.fakt_ansicht_utc"), (183872, 258328))
        check("Lauf 1: Zeilen und Ansichten zu A99001/A99002", one(con, """
            SELECT (count(*), sum(f.ansichten)) FROM mart.fakt_ansicht f JOIN mart.dim_artikel a USING (artikel_sid)
            WHERE a.ist_inferred"""), (490, 493))
        merge_fact_view("mart.fakt_ansicht", CUT_ZURICH, ZURICH_DAY)
        check("zweiter Lauf ohne neue Daten ändert nichts",
              one(con, "SELECT (count(*), sum(ansichten)) FROM mart.fakt_ansicht"), (183753, 258302))
        # Fehlerhaftes Muster: nur Tage anfügen, die in der Fact Table noch fehlen
        con.execute("CREATE TABLE qualitaet.fakt_ansicht_anfuegen AS SELECT * FROM mart.fakt_ansicht")

# Lauf 2 nach 14.30
con.execute("CREATE TABLE qualitaet.fakt_ansicht_lauf1 AS SELECT * FROM mart.fakt_ansicht")
con.execute(INFERRED)
check("zweiter INSERT der Inferred Members legt nichts an",
      one(con, "SELECT count(*) FROM mart.dim_artikel WHERE ist_inferred"), 2)
merge_fact_view("mart.fakt_ansicht", CUT_ZURICH, ZURICH_DAY)
merge_fact_view("mart.fakt_ansicht_utc", CUT_UTC, UTC_DAY)
check("fakt_ansicht, Lauf 2 nach 14.30: Zeilen", one(con, "SELECT count(*) FROM mart.fakt_ansicht"), 184342)
check("fakt_ansicht, Summe ansichten", one(con, "SELECT sum(ansichten) FROM mart.fakt_ansicht"), 259269)
check("fakt_ansicht, Gegenprobe UTC (KONTROLLWERTE.md)",
      one(con, "SELECT (count(*), sum(ansichten)) FROM mart.fakt_ansicht_utc"), (184460, 259295))
check("Lauf 2: neue Zeilen, Ansichten in neuen Zeilen, Zuwachs in bestehenden Zeilen", one(con, """
    SELECT (count(*) FILTER (WHERE b.besucher_id IS NULL),
            sum(f.ansichten) FILTER (WHERE b.besucher_id IS NULL),
            sum(f.ansichten - b.ansichten) FILTER (WHERE b.besucher_id IS NOT NULL))
    FROM mart.fakt_ansicht f
    LEFT JOIN qualitaet.fakt_ansicht_lauf1 b USING (datum_sid, besucher_id, artikel_sid, kanal_sid)"""), (589, 589, 378))
con.execute(f"""
    INSERT INTO qualitaet.fakt_ansicht_anfuegen
    SELECT * FROM ({fact_view_source(CUT_ZURICH, ZURICH_DAY)}) q
    WHERE q.datum_sid NOT IN (SELECT DISTINCT datum_sid FROM qualitaet.fakt_ansicht_anfuegen)""")
check("Muster «fehlende Tage anfügen» bleibt bei Lauf 1 stehen",
      one(con, "SELECT (count(*), sum(ansichten)) FROM qualitaet.fakt_ansicht_anfuegen"), (183753, 258302))
check("fakt_ansicht, Grain eindeutig", one(con, """
    SELECT count(*) - count(DISTINCT (datum_sid, besucher_id, artikel_sid, kanal_sid)) FROM mart.fakt_ansicht"""), 0)
check("fakt_ansicht, Zeilen und Ansichten zu A99001/A99002", one(con, """
    SELECT (count(*), sum(f.ansichten)) FROM mart.fakt_ansicht f JOIN mart.dim_artikel a USING (artikel_sid)
    WHERE a.ist_inferred"""), (636, 640))
check("Events zu A99001/A99002 im Geschäftsjahr", one(con, f"""
    SELECT count(*) FROM core.event WHERE artikel_id IN ('A99001', 'A99002') AND {CUT_ZURICH}"""), 640)
check("fakt_ansicht, Zeilen mit artikel_sid -1", one(con, "SELECT count(*) FROM mart.fakt_ansicht WHERE artikel_sid = -1"), 0)
check("fakt_ansicht, Zeilen nicht angemeldet (kunde_sid -2)",
      one(con, "SELECT count(*) FROM mart.fakt_ansicht WHERE kunde_sid = -2"), 99571)
check("fakt_ansicht, Zeilen mit kunde_sid -1", one(con, "SELECT count(*) FROM mart.fakt_ansicht WHERE kunde_sid = -1"), 2152)
check("dim_artikel nach Sprint 3: Sätze, aktuell", one(con, """
    SELECT (count(*), count(*) FILTER (WHERE ist_aktuell)) FROM mart.dim_artikel"""), (49432, 29123))
check("Events ohne kunde_id im Geschäftsjahr, Anteil in Prozent", one(con, f"""
    SELECT round(100.0 * count(*) FILTER (WHERE kunde_id IS NULL) / count(*), 1) FROM core.event WHERE {CUT_ZURICH}"""), 27.1)
check("Besucher im Geschäftsjahr", one(con, f"SELECT count(DISTINCT besucher_id) FROM core.event WHERE {CUT_ZURICH}"), 143693)
check("Events nach dem Ladeschnitt (Europe/Zurich)", one(con, f"SELECT count(*) FROM core.event WHERE NOT ({CUT_ZURICH})"), 342)
check("davon zwischen 23.00 und 24.00 UTC am 31.12.2025", one(con, f"""
    SELECT count(*) FROM core.event WHERE NOT ({CUT_ZURICH}) AND {CUT_UTC}"""), 92)
check("Ansichten, deren Tag in UTC und in Europe/Zurich verschieden ist", one(con, f"""
    SELECT count(*) FROM core.event WHERE typ = 'ansicht' AND {CUT_ZURICH} AND datum <> CAST(zeitpunkt_utc AS DATE)"""),
      10053)

# ==========================================================================
# Sprint 4: Umsatz und Ansichten je Monat und Kategorie (sql/50_analyse)
# ==========================================================================
print("\nSprint 4, gemeinsame Auswertung")
ANALYSIS = """
WITH revenue AS (
    SELECT d.jahr, d.monat, coalesce(a.kategorie, 'ohne Kategorie') AS kategorie, sum(f.umsatz) AS umsatz
    FROM mart.fakt_bestellung f
    JOIN mart.dim_datum d   ON d.datum_sid = f.datum_sid
    JOIN mart.dim_artikel a ON a.artikel_sid = f.artikel_sid
    GROUP BY 1, 2, 3
), views AS (
    SELECT d.jahr, d.monat, coalesce(a.kategorie, 'ohne Kategorie') AS kategorie, sum(f.ansichten) AS ansichten
    FROM mart.fakt_ansicht f
    JOIN mart.dim_datum d   ON d.datum_sid = f.datum_sid
    JOIN mart.dim_artikel a ON a.artikel_sid = f.artikel_sid
    GROUP BY 1, 2, 3
)
SELECT coalesce(r.jahr, v.jahr) AS jahr, coalesce(r.monat, v.monat) AS monat,
       coalesce(r.kategorie, v.kategorie) AS kategorie,
       r.umsatz, v.ansichten, round(r.umsatz / nullif(v.ansichten, 0), 2) AS umsatz_je_ansicht
FROM revenue r
FULL OUTER JOIN views v ON r.jahr = v.jahr AND r.monat = v.monat AND r.kategorie = v.kategorie
"""
con.execute(f"CREATE TABLE qualitaet.umsatz_je_ansicht AS {ANALYSIS}")
check("Ergebnis, Zeilen", one(con, "SELECT count(*) FROM qualitaet.umsatz_je_ansicht"), 336)
check("Invariante Summe umsatz", one(con, "SELECT sum(umsatz) FROM qualitaet.umsatz_je_ansicht"), 4299423.38)
check("Invariante Summe ansichten", one(con, "SELECT sum(ansichten) FROM qualitaet.umsatz_je_ansicht"), 259269)
check("Kategoriewerte", one(con, "SELECT count(DISTINCT kategorie) FROM qualitaet.umsatz_je_ansicht"), 28)
check("Zeilen ohne Umsatz", one(con, "SELECT count(*) FROM qualitaet.umsatz_je_ansicht WHERE umsatz IS NULL"), 12)
check("Zeilen ohne Ansichten", one(con, "SELECT count(*) FROM qualitaet.umsatz_je_ansicht WHERE ansichten IS NULL"), 0)
check("Höchstwert umsatz_je_ansicht", one(con, """
    SELECT (monat, kategorie, umsatz_je_ansicht) FROM qualitaet.umsatz_je_ansicht
    ORDER BY umsatz_je_ansicht DESC NULLS LAST LIMIT 1"""), (12, "Outerwear & Coats", 47.99))
check("Top 5 Kategorien nach Umsatz", [r[0] for r in rows(con, """
    SELECT kategorie FROM qualitaet.umsatz_je_ansicht GROUP BY 1 ORDER BY sum(umsatz) DESC NULLS LAST LIMIT 5""")],
      ["Outerwear & Coats", "Jeans", "Sweaters", "Suits & Sport Coats", "Fashion Hoodies & Sweatshirts"])
check("Fact-Zeilen der beiden Beiträge", one(con, """
    SELECT (SELECT count(*) FROM mart.fakt_bestellung) + (SELECT count(*) FROM mart.fakt_ansicht)"""), 255975)
check("direkter JOIN der beiden Fact Tables, Summe umsatz", one(con, """
    WITH r AS (SELECT d.monat, a.kategorie, f.umsatz FROM mart.fakt_bestellung f
               JOIN mart.dim_datum d USING (datum_sid) JOIN mart.dim_artikel a USING (artikel_sid)),
         v AS (SELECT d.monat, a.kategorie, f.ansichten FROM mart.fakt_ansicht f
               JOIN mart.dim_datum d USING (datum_sid) JOIN mart.dim_artikel a USING (artikel_sid))
    SELECT sum(r.umsatz) FROM r JOIN v ON r.monat = v.monat AND r.kategorie = v.kategorie"""), 3486918837.45)
check("kleinste Zelle Monat x Kategorie: Kunden mit Umsatz", one(con, """
    SELECT min(n) FROM (
        SELECT d.monat, coalesce(a.kategorie, 'ohne Kategorie'), count(DISTINCT k.kunde_id) AS n
        FROM mart.fakt_bestellung f JOIN mart.dim_datum d USING (datum_sid)
        JOIN mart.dim_artikel a USING (artikel_sid) JOIN mart.dim_kunde k USING (kunde_sid)
        GROUP BY 1, 2)"""), 1)
check("Zellen mit weniger als fünf Kunden", one(con, """
    SELECT count(*) FROM (
        SELECT d.monat, coalesce(a.kategorie, 'ohne Kategorie'), count(DISTINCT k.kunde_id) AS n
        FROM mart.fakt_bestellung f JOIN mart.dim_datum d USING (datum_sid)
        JOIN mart.dim_artikel a USING (artikel_sid) JOIN mart.dim_kunde k USING (kunde_sid)
        GROUP BY 1, 2) WHERE n < 5"""), 4)
check("kleinste Zelle Monat x Kategorie: Besucher mit Ansichten", one(con, """
    SELECT min(n) FROM (
        SELECT d.monat, coalesce(a.kategorie, 'ohne Kategorie'), count(DISTINCT f.besucher_id) AS n
        FROM mart.fakt_ansicht f JOIN mart.dim_datum d USING (datum_sid)
        JOIN mart.dim_artikel a USING (artikel_sid)
        GROUP BY 1, 2)"""), 9)
check("Zusatz: Ansichten und Retouren je Kategorie, Summe retourwert", one(con, """
    WITH ret AS (SELECT coalesce(a.kategorie, 'ohne Kategorie') AS kategorie, sum(f.retourwert) AS retourwert
                 FROM mart.fakt_retoure f JOIN mart.dim_artikel a USING (artikel_sid) GROUP BY 1),
         vw AS (SELECT coalesce(a.kategorie, 'ohne Kategorie') AS kategorie, sum(f.ansichten) AS ansichten
                FROM mart.fakt_ansicht f JOIN mart.dim_artikel a USING (artikel_sid) GROUP BY 1)
    SELECT sum(retourwert) FROM ret FULL OUTER JOIN vw USING (kategorie)"""), 509254.25)

# ==========================================================================
# Weitere Werte aus den Kommentaren der Lösungsdateien
# ==========================================================================
print("\nWerte aus den Lösungsdateien")
check("Zeilen ohne Umsatz gehören zur Kategorie", rows(con, """
    SELECT DISTINCT kategorie FROM qualitaet.umsatz_je_ansicht WHERE umsatz IS NULL"""), [("unbekannt",)])
check("direkter JOIN, Vielfaches des richtigen Umsatzes", round(3486918837.45 / 4299423.38), 811)
check("Zellen unter fünf Kunden: Monat, Kategorie, Kunden", rows(con, """
    SELECT d.monat, coalesce(a.kategorie, 'ohne Kategorie'), count(DISTINCT k.kunde_id) AS n
    FROM mart.fakt_bestellung f JOIN mart.dim_datum d USING (datum_sid)
    JOIN mart.dim_artikel a USING (artikel_sid) JOIN mart.dim_kunde k USING (kunde_sid)
    GROUP BY 1, 2 HAVING n < 5 ORDER BY n, 1"""),
      [(3, "Clothing Sets", 1), (1, "Clothing Sets", 3), (5, "Clothing Sets", 3), (4, "Clothing Sets", 4)])
check("Key-Format: kunde_id ausserhalb K und sechs Ziffern", one(con, """
    SELECT count(*) FROM mart.dim_kunde WHERE kunde_sid > 0 AND NOT regexp_full_match(kunde_id, 'K[0-9]{6}')"""), 0)
check("Key-Format: artikel_id ausserhalb A und fünf Ziffern", one(con, """
    SELECT count(*) FROM mart.dim_artikel WHERE artikel_sid > 0 AND NOT regexp_full_match(artikel_id, 'A[0-9]{5}')"""), 0)
check("negative Bestände", one(con, "SELECT count(*) FROM core.bestand WHERE bestand < 0"), 0)
check("lager_id ohne Satz in dim_lager: Bestand, Retouren", one(con, """
    SELECT ((SELECT count(DISTINCT lager_id) FROM core.bestand b
             WHERE NOT EXISTS (SELECT 1 FROM mart.dim_lager d WHERE d.lager_id = b.lager_id)),
            (SELECT count(DISTINCT lager_id) FROM core.retoure r
             WHERE NOT EXISTS (SELECT 1 FROM mart.dim_lager d WHERE d.lager_id = r.lager_id)))"""), (0, 0))
check("Retouren ohne Satz in dim_grund", one(con, """
    SELECT count(*) FROM core.retoure r WHERE NOT EXISTS (SELECT 1 FROM mart.dim_grund d WHERE d.grund_id = r.grund_id)"""), 0)
check("fakt_retoure, Zeilen mit artikel_sid, grund_sid, lager_sid -1", one(con, """
    SELECT (count(*) FILTER (WHERE artikel_sid = -1), count(*) FILTER (WHERE grund_sid = -1),
            count(*) FILTER (WHERE lager_sid = -1)) FROM mart.fakt_retoure"""), (0, 0, 0))
check("Retouren ohne Bestellbezug: Anzahl, Wert", one(con, """
    SELECT (count(*), CAST(sum(retourwert) AS DOUBLE)) FROM core.retoure WHERE ist_ohne_bestellbezug"""), (53, 5836.40))
check("aktuelle Sätze je Segment in dim_kunde", rows(con, """
    SELECT segment, count(*) FROM mart.dim_kunde WHERE ist_aktuell AND kunde_sid > 0 GROUP BY 1 ORDER BY 2 DESC"""),
      [("neu", 61780), ("privat", 29380), ("geschaeft", 2847), ("grosskunde", 36)])
check("Kundennummern ohne Stammsatz in Bestellungen", one(con, """
    SELECT count(DISTINCT kunde_id) FROM core.bestellung b
    WHERE NOT EXISTS (SELECT 1 FROM core.kunde_abzug k WHERE k.kunde_id = b.kunde_id)"""), 1164)
check("direkter JOIN, Umsatz je Ansicht Dezember, Outerwear & Coats (richtig 47.99)", one(con, """
    WITH o AS (SELECT d.monat, a.kategorie, f.umsatz FROM mart.fakt_bestellung f
               JOIN mart.dim_datum d USING (datum_sid) JOIN mart.dim_artikel a USING (artikel_sid)),
         v AS (SELECT d.monat, a.kategorie, f.ansichten FROM mart.fakt_ansicht f
               JOIN mart.dim_datum d USING (datum_sid) JOIN mart.dim_artikel a USING (artikel_sid))
    SELECT round(sum(o.umsatz) / sum(v.ansichten), 2)
    FROM o JOIN v ON v.monat = o.monat AND v.kategorie = o.kategorie
    WHERE o.monat = 12 AND o.kategorie = 'Outerwear & Coats'"""), 95.42)
check("Umsatz je Ansicht über das ganze Jahr", one(con, """
    SELECT round(sum(umsatz) / sum(ansichten), 2) FROM qualitaet.umsatz_je_ansicht"""), 16.58)
check("Kategorie unbekannt: Zeilen, Ansichten", one(con, """
    SELECT (count(*), sum(ansichten)) FROM qualitaet.umsatz_je_ansicht WHERE kategorie = 'unbekannt'"""), (12, 640))
check("ohne Kategorie: Zeilen, Umsatz, Ansichten", one(con, """
    SELECT (count(*), CAST(sum(umsatz) AS DOUBLE), sum(ansichten))
    FROM qualitaet.umsatz_je_ansicht WHERE kategorie = 'ohne Kategorie'"""), (12, 8376.48, 504))
check("Positionen ohne Bestellung, deren eigener Status nicht storniert ist", one(con, """
    SELECT count(*) FROM core.bestellposition WHERE NOT hat_bestellung AND status <> 'storniert'"""), 127)
check("Bestellungen hinter den Zeilen mit kunde_sid -1 in fakt_bestellung", one(con, """
    SELECT count(DISTINCT bestell_id) FROM mart.fakt_bestellung WHERE kunde_sid = -1"""), 1296)
check("fakt_retoure, kunde_sid -1: Kundennummer ohne Stammsatz, ohne Kundennummer", one(con, """
    SELECT (count(r.kunde_id), count(*) - count(r.kunde_id))
    FROM mart.fakt_retoure f JOIN core.retoure r USING (retoure_id) WHERE f.kunde_sid = -1"""), (156, 2))
check("fakt_ansicht vor 14.30, Zeilen mit kunde_sid -2 und -1", one(con, """
    SELECT (count(*) FILTER (WHERE kunde_sid = -2), count(*) FILTER (WHERE kunde_sid = -1))
    FROM qualitaet.fakt_ansicht_lauf1"""), (99190, 2148))
check("fakt_ansicht, Ansichten mit kunde_sid -1",
      one(con, "SELECT sum(ansichten) FROM mart.fakt_ansicht WHERE kunde_sid = -1"), 4055)
check("Dezember, Outerwear & Coats: Bestellzeilen, Ansichtszeilen", one(con, """
    SELECT ((SELECT count(*) FROM mart.fakt_bestellung f JOIN mart.dim_datum d USING (datum_sid)
             JOIN mart.dim_artikel a USING (artikel_sid) WHERE d.monat = 12 AND a.kategorie = 'Outerwear & Coats'),
            (SELECT count(*) FROM mart.fakt_ansicht f JOIN mart.dim_datum d USING (datum_sid)
             JOIN mart.dim_artikel a USING (artikel_sid) WHERE d.monat = 12 AND a.kategorie = 'Outerwear & Coats'))"""),
      (512, 1018))
check("Clothing Sets, Kunden im ersten und im zweiten Quartal", [r[0] for r in rows(con, """
    SELECT count(DISTINCT k.kunde_id) FROM mart.fakt_bestellung f JOIN mart.dim_datum d USING (datum_sid)
    JOIN mart.dim_artikel a USING (artikel_sid) JOIN mart.dim_kunde k USING (kunde_sid)
    WHERE a.kategorie = 'Clothing Sets' AND d.quartal <= 2 GROUP BY d.quartal ORDER BY d.quartal""")], [11, 14])
check("INNER JOIN statt FULL OUTER JOIN, Summe ansichten", one(con, """
    SELECT sum(ansichten) FROM qualitaet.umsatz_je_ansicht WHERE umsatz IS NOT NULL AND ansichten IS NOT NULL"""), 258629)
check("Umsatz der fünf umsatzstärksten Kategorien", [float(r[0]) for r in rows(con, """
    SELECT sum(umsatz) FROM qualitaet.umsatz_je_ansicht GROUP BY kategorie
    ORDER BY sum(umsatz) DESC NULLS LAST LIMIT 5""")], [524416.14, 497493.46, 335046.78, 263015.83, 254933.14])
check("Nachlieferungen, Zeilen je Lieferung", [r[0] for r in rows(con, """
    SELECT count(*) FROM raw_web.event GROUP BY geladen_am ORDER BY geladen_am""")], [818607, 3980, 3870, 3700])

# ==========================================================================
# Reflexionen 1 bis 3 (reflexion-*.md): Zahlen aus Aufgaben und Lösungen
# ==========================================================================
print("\nReflexionen 1 bis 3")
VIEWS = "typ = 'ansicht' AND ist_vor_ladeschnitt"
BEFORE_NL3 = f"geladen_am < TIMESTAMP '{COURSE_DAY} 14:30'"
GRAIN_VARIANTS = """
    SELECT (count(*), count(DISTINCT (datum, besucher_id, artikel_id, kanal)), count(DISTINCT (datum, artikel_id, kanal)))
    FROM core.event WHERE {views}"""
e_rows, b_rows, t_rows = one(con, GRAIN_VARIANTS.format(views=VIEWS))
check("Reflexion 1: Zeilen der Varianten E, B, T nach allen Nachlieferungen", (e_rows, b_rows, t_rows),
      (259269, 184342, 183767))
check("Reflexion 1: dieselben vor der dritten Nachlieferung",
      one(con, GRAIN_VARIANTS.format(views=f"{VIEWS} AND {BEFORE_NL3}")), (258302, 183753, 183203))
check("Reflexion 1: T spart gegenüber B Zeilen, in Prozent", (b_rows - t_rows, round(100 * (b_rows - t_rows) / b_rows, 1)),
      (575, 0.3))
check("Reflexion 1: E hat mehr Zeilen als B, in Prozent", round(100 * (e_rows - b_rows) / b_rows), 41)
check("Reflexion 1: Zellen von T, davon mit einem Besucher, mit fünf und mehr, höchstens", one(con, f"""
    SELECT (count(*), count(*) FILTER (WHERE visitors = 1), count(*) FILTER (WHERE visitors >= 5), max(visitors))
    FROM (SELECT datum, artikel_id, kanal, count(DISTINCT besucher_id) AS visitors
          FROM core.event WHERE {VIEWS} GROUP BY 1, 2, 3)"""), (183767, 183198, 0, 3))
check("Reflexion 1: Zellen Monat x Kategorie, kleinste Zahl Besucher", one(con, """
    SELECT (count(*), min(n)) FROM (
        SELECT d.monat, coalesce(a.kategorie, 'ohne Kategorie'), count(DISTINCT f.besucher_id) AS n
        FROM mart.fakt_ansicht f JOIN mart.dim_datum d USING (datum_sid)
        JOIN mart.dim_artikel a USING (artikel_sid)
        GROUP BY 1, 2)"""), (336, 9))
check("Reflexion 1: Ansichten nicht angemeldeter Besucher, in fakt_ansicht (kunde_sid -2), Anteil in Prozent",
      one(con, f"""
    SELECT ((SELECT count(*) FROM core.event WHERE {VIEWS} AND kunde_id IS NULL),
            (SELECT sum(ansichten) FROM mart.fakt_ansicht WHERE kunde_sid = -2),
            (SELECT round(100.0 * sum(ansichten) FILTER (WHERE kunde_sid = -2) / sum(ansichten), 1)
             FROM mart.fakt_ansicht))"""), (99571, 99571, 38.4))
check("Reflexion 1: verschiedene Besucher mit Ansichten im Jahr, Summe der Monatswerte", one(con, f"""
    SELECT ((SELECT count(DISTINCT besucher_id) FROM core.event WHERE {VIEWS}),
            (SELECT sum(n) FROM (SELECT month(datum), count(DISTINCT besucher_id) AS n
                                 FROM core.event WHERE {VIEWS} GROUP BY 1)))"""), (143640, 155338))
check("Reflexion 1: Dezember, Outerwear & Coats: verschiedene Besucher, Summe der Tageswerte", one(con, """
    WITH december AS (
        SELECT d.datum, f.besucher_id FROM mart.fakt_ansicht f
        JOIN mart.dim_datum d USING (datum_sid) JOIN mart.dim_artikel a USING (artikel_sid)
        WHERE d.monat = 12 AND a.kategorie = 'Outerwear & Coats')
    SELECT ((SELECT count(DISTINCT besucher_id) FROM december),
            (SELECT sum(n) FROM (SELECT datum, count(DISTINCT besucher_id) AS n FROM december GROUP BY 1)))"""),
      (999, 1006))
check("Reflexion 1: dritte Nachlieferung, neue Zeilen in E, neue und geänderte Zeilen in B", one(con, f"""
    SELECT ((SELECT count(*) FROM core.event WHERE {VIEWS} AND NOT ({BEFORE_NL3})),
            (SELECT count(*) FROM mart.fakt_ansicht f
             WHERE NOT EXISTS (SELECT 1 FROM qualitaet.fakt_ansicht_lauf1 b
                               WHERE (b.datum_sid, b.besucher_id, b.artikel_sid, b.kanal_sid)
                                   = (f.datum_sid, f.besucher_id, f.artikel_sid, f.kanal_sid))),
            (SELECT count(*) FROM mart.fakt_ansicht f
             JOIN qualitaet.fakt_ansicht_lauf1 b USING (datum_sid, besucher_id, artikel_sid, kanal_sid)
             WHERE f.ansichten <> b.ansichten OR f.kunde_sid <> b.kunde_sid))"""), (967, 589, 377))

check("Reflexion 2: Kunden je Vollabzug", [r[0] for r in rows(con, """
    SELECT count(*) FROM core.kunde_abzug GROUP BY abzug_am ORDER BY abzug_am""")], [81195, 87526, 94043])
check("Reflexion 2: Versionen in dim_kunde ohne Platzhalter",
      one(con, "SELECT count(*) FROM mart.dim_kunde WHERE kunde_sid > 0"), 116682)
check("Reflexion 2: Segmentwechsel je Abzugstag", rows(con, """
    SELECT strftime(gueltig_ab, '%d.%m.'), count(*) FROM (
        SELECT gueltig_ab, row_number() OVER (PARTITION BY kunde_id ORDER BY gueltig_ab) AS version_no
        FROM mart.dim_kunde WHERE kunde_sid > 0)
    WHERE version_no > 1 GROUP BY 1 ORDER BY 1"""), [("15.07.", 10665), ("15.11.", 11974)])
check("Reflexion 2: Kunden mit zwei verschiedenen Orten in dim_kunde", one(con, """
    SELECT count(*) FROM (SELECT kunde_id FROM mart.dim_kunde WHERE kunde_sid > 0 GROUP BY 1
                          HAVING count(DISTINCT ort) > 1)"""), 0)
# Datei von Team A mit nur dem neusten Abzug, auf einer Kopie von dim_kunde
con.execute("CREATE TABLE qualitaet.dim_kunde_neuster_abzug AS SELECT * FROM mart.dim_kunde")
newest_only = DIMENSIONS.split("-- Team B: dim_artikel")[0]
run(con, newest_only.replace("mart.dim_kunde", "qualitaet.dim_kunde_neuster_abzug")
                    .replace("FROM core.kunde_abzug",
                             "FROM (SELECT * FROM core.kunde_abzug WHERE abzug_am = DATE '2025-11-15')"))
check("Reflexion 2: nur neuster Abzug, Sätze unverändert, Kunden ohne genau einen aktuellen Satz, Überschneidungen",
      one(con, """
    SELECT ((SELECT count(*) FROM qualitaet.dim_kunde_neuster_abzug),
            (SELECT count(*) FROM (SELECT kunde_id FROM qualitaet.dim_kunde_neuster_abzug GROUP BY 1
                                   HAVING count(*) FILTER (WHERE ist_aktuell) <> 1)),
            (SELECT count(*) FROM qualitaet.dim_kunde_neuster_abzug a JOIN qualitaet.dim_kunde_neuster_abzug b
               ON a.kunde_id = b.kunde_id AND a.kunde_sid < b.kunde_sid
              AND a.gueltig_ab < b.gueltig_bis AND b.gueltig_ab < a.gueltig_bis))"""), (116684, 22353, 22639))
check("Reflexion 2: Positionen mit bekanntem Kunden",
      one(con, "SELECT count(*) FROM mart.fakt_bestellung WHERE kunde_sid > 0"), 69731)
check("Reflexion 2: Positionen im Fenster vor einem Segmentwechsel, Umsatz", one(con, """
    SELECT (count(*), CAST(sum(f.umsatz) AS DOUBLE))
    FROM mart.fakt_bestellung f
    JOIN mart.dim_datum d ON d.datum_sid = f.datum_sid
    JOIN mart.dim_kunde k ON k.kunde_sid = f.kunde_sid
    WHERE (k.gueltig_bis = DATE '2025-07-15' AND d.datum >= DATE '2025-03-15')
       OR (k.gueltig_bis = DATE '2025-11-15' AND d.datum >= DATE '2025-07-15')"""), (36209, 2235560.10))
check("Reflexion 2: Positionen vor dem ersten Abzug, Umsatz", one(con, """
    SELECT (count(*), CAST(sum(f.umsatz) AS DOUBLE))
    FROM mart.fakt_bestellung f JOIN mart.dim_datum d USING (datum_sid)
    WHERE d.datum < DATE '2025-03-15' AND f.kunde_sid > 0"""), (9919, 592443.51))
check("Reflexion 2: Umsatz im Segment neu, Version am Bestelltag und aktuelle Version", one(con, """
    SELECT (CAST(sum(f.umsatz) FILTER (WHERE k.segment = 'neu') AS DOUBLE),
            CAST(sum(f.umsatz) FILTER (WHERE c.segment = 'neu') AS DOUBLE))
    FROM mart.fakt_bestellung f
    JOIN mart.dim_kunde k ON k.kunde_sid = f.kunde_sid
    LEFT JOIN mart.dim_kunde c ON c.kunde_id = k.kunde_id AND c.ist_aktuell AND c.kunde_sid > 0"""),
      (2598403.25, 521608.19))
check("Reflexion 2: erste Nachlieferung, Zeilen in RAW, Zuwachs von CORE", one(con, f"""
    SELECT ((SELECT count(*) FROM raw_web.event WHERE geladen_am = TIMESTAMP '{COURSE_DAY} 10:30'),
            (SELECT count(*) FROM core.event WHERE geladen_am = TIMESTAMP '{COURSE_DAY} 10:30'))"""), (3980, 3460))
check("Reflexion 2: schon geladene Events je Nachlieferung, davon Ansichten", rows(con, """
    WITH delivered AS (SELECT satz->>'event_id' AS event_id, satz->>'typ' AS typ, geladen_am FROM raw_web.event)
    SELECT count(*), count(*) FILTER (WHERE typ = 'ansicht')
    FROM delivered r
    WHERE EXISTS (SELECT 1 FROM core.event e WHERE e.event_id = r.event_id AND e.geladen_am < r.geladen_am)
    GROUP BY geladen_am ORDER BY geladen_am"""), [(520, 164), (490, 183), (490, 148)])
check("Reflexion 2: Ansichten im Juni nach der Erstlieferung, Zuwachs je Nachlieferung", [r[0] for r in rows(con, f"""
    SELECT count(*) FROM core.event WHERE {VIEWS} AND month(datum) = 6 GROUP BY geladen_am ORDER BY geladen_am""")],
      [19518, 71, 92, 69])
check("Reflexion 2: Juni in fakt_ansicht vor und nach der dritten Nachlieferung", one(con, """
    SELECT ((SELECT sum(f.ansichten) FROM qualitaet.fakt_ansicht_lauf1 f JOIN mart.dim_datum d USING (datum_sid)
             WHERE d.monat = 6),
            (SELECT sum(f.ansichten) FROM mart.fakt_ansicht f JOIN mart.dim_datum d USING (datum_sid)
             WHERE d.monat = 6))"""), (19681, 19750))

check("Reflexion 3: Bestellungen je Tag ohne den 12.2., kleinste, grösste Zahl, Mittel, Tage", one(con, """
    SELECT (min(n), max(n), CAST(round(avg(n)) AS INTEGER), count(*))
    FROM (SELECT bestelltag, count(*) AS n FROM core.bestellung GROUP BY 1)"""), (83, 304, 160, 364))
check("Reflexion 3: Positionen vom 12.2., davon ohne Bestellung", one(con, """
    SELECT (count(*), count(*) FILTER (WHERE NOT hat_bestellung))
    FROM core.bestellposition WHERE quelldatei LIKE '%2025-02-12%'"""), (124, 124))
check("Reflexion 3: Retouren je Grund im Jahr, kleinste und grösste Zahl, je Grund und Tag", one(con, """
    SELECT (min(n), max(n), CAST(round(avg(n) / 365) AS INTEGER))
    FROM (SELECT grund_sid, count(*) AS n FROM mart.fakt_retoure GROUP BY 1)"""), (1350, 1446, 4))

# ==========================================================================
# Governance-Angaben (sql/40_qualitaet/governance_gate.sql)
# ==========================================================================
print("\nGovernance-Angaben")
COMMENT = """$$
owner:            {owner}
classification:   {classification}
source_lineage:   {lineage}
contract_version: {version}
freshness_slo:    {slo}
$$"""
GOVERNANCE = {
    "core.bestellung": ("Team A", "vertraulich", "raw_shop.bestellung", "1.0", "verfügbar bis 03.00 des Folgetags"),
    "core.bestellposition": ("Team A", "vertraulich", "raw_shop.bestellposition, core.bestellung", "1.0",
                             "verfügbar bis 03.00 des Folgetags"),
    "core.kunde_abzug": ("Team A", "vertraulich", "raw_crm.kunde", "1.0", "nach jedem Vollabzug, bis 07.00"),
    "mart.dim_kunde": ("Team A", "vertraulich", "core.kunde_abzug", "1.0", "verfügbar bis 07.00 des Folgetags"),
    "mart.dim_artikel": ("Team B", "intern", "core.artikel, core.preishistorie", "1.1",
                         "verfügbar bis 07.00 des Folgetags"),
}
for table, (owner, cls, lineage, version, slo) in GOVERNANCE.items():
    con.execute(f"COMMENT ON TABLE {table} IS " + COMMENT.format(
        owner=owner, classification=cls, lineage=lineage, version=version, slo=slo))
# Gate wie in Snowflake, dort über information_schema.tables.comment
GATE = """
SELECT table_schema, table_name, 'fehlende Governance-Angabe' AS finding
FROM information_schema.tables
WHERE table_schema IN ('core', 'mart')
  AND (TABLE_COMMENT IS NULL
       OR TABLE_COMMENT NOT LIKE '%owner:%'
       OR TABLE_COMMENT NOT LIKE '%classification:%'
       OR TABLE_COMMENT NOT LIKE '%source_lineage:%'
       OR TABLE_COMMENT NOT LIKE '%contract_version:%'
       OR TABLE_COMMENT NOT LIKE '%freshness_slo:%')
ORDER BY 1, 2"""
missing = [f"{s}.{t}" for s, t, _ in rows(con, GATE)]
check("Gate meldet Objekte ohne die fünf Angaben (hier ohne Kommentar)", len(missing),
      one(con, "SELECT count(*) FROM information_schema.tables WHERE table_schema IN ('core', 'mart')") - len(GOVERNANCE))
check("Gate meldet ein kommentiertes Objekt nicht", "mart.dim_artikel" in missing, False)

finish()
