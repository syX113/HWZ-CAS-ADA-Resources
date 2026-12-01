"""Lokaler Übungsweg für Tag 7 ohne Snowflake.

Das Skript lädt die Dateien aus daten/ in DuckDB, und zwar unter denselben
Namen wie in Snowflake: SHOP.RAW.BESTELLUNG, CRM.RAW.KUNDE und so weiter.
Dazu kommt die Datenbank ARBEIT für eigene Tabellen. Danach führt es
SQL-Dateien des Tages aus und zeigt jedes Ergebnis an.

Aufruf aus dem Hauptordner des Repositorys:

    .venv/bin/python tag07_sql/local_duckdb.py load
    .venv/bin/python tag07_sql/local_duckdb.py run tag07_sql/<datei>.sql
    .venv/bin/python tag07_sql/local_duckdb.py query "SELECT count(*) FROM SHOP.RAW.BESTELLUNG"
    .venv/bin/python tag07_sql/local_duckdb.py shell

load liest die Rohdaten (rund eine Minute) und führt danach die beiden
Vorbereitungsskripte aus. Die Datenbankdateien liegen in ausgabe/tag07_duckdb/
und werden nicht versioniert. --db-dir wählt einen anderen Ordner.

Die Aufgaben sind in Snowflake-Syntax geschrieben. Wenige Ausdrücke kennt
DuckDB nicht; das Skript übersetzt sie vor dem Ausführen (siehe TRANSLATIONS
und MACROS). Anweisungen, die es nur in Snowflake gibt, etwa USE WAREHOUSE,
überspringt es.
"""
from __future__ import annotations

import argparse
import datetime as dt
import decimal
import re
import sys
import time
from pathlib import Path

import duckdb

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
from tools import paths  # noqa: E402

DAY_FOLDER = Path(__file__).resolve().parent
DEFAULT_DB_DIR = paths.OUTPUT / "tag07_duckdb"
CATALOGS = ["SHOP", "CRM", "PIM", "LAGER", "RETOURE", "ALTSYSTEM", "WEB", "REFERENZ", "ARBEIT"]
PREPARATION = ["vorbereitung-1_kernschicht.sql", "vorbereitung-2_dimensionen.sql"]

# Rohtabellen wie in Snowflake (Snowflake Setup/setup.sql): Spalte, Typ, Spalte in der Datei
CSV = "CSV"
TABLES = {
    "SHOP.RAW.BESTELLUNG": (paths.SHOP_ORDERS, "bestellung_*.csv", [
        ("bestell_id", "VARCHAR"), ("kunde_id", "VARCHAR"), ("bestelldatum", "TIMESTAMP"),
        ("status", "VARCHAR"), ("kanal", "VARCHAR"), ("anzahl_artikel", "DECIMAL(3,0)")]),
    "SHOP.RAW.BESTELLPOSITION": (paths.SHOP_ORDER_LINES, "bestellposition_*.csv", [
        ("bestell_id", "VARCHAR"), ("position_nr", "DECIMAL(4,0)"), ("artikel_id", "VARCHAR"),
        ("menge", "DECIMAL(4,0)"), ("einzelpreis", "VARCHAR"), ("status", "VARCHAR")]),
    "CRM.RAW.KUNDE": (paths.CRM, "kunde_*.csv.gz", [
        ("kunde_id", "VARCHAR"), ("name", "VARCHAR"), ("email", "VARCHAR"),
        ("alter_jahre", "DECIMAL(3,0)", "alter"), ("geschlecht", "VARCHAR"), ("ort", "VARCHAR"),
        ("plz", "VARCHAR"), ("region", "VARCHAR"), ("land", "VARCHAR"),
        ("akquisitionskanal", "VARCHAR"), ("segment", "VARCHAR"), ("erfasst_am", "DATE")]),
    "PIM.RAW.ARTIKEL": (paths.PIM, "artikel.csv", [
        ("artikel_id", "VARCHAR"), ("bezeichnung", "VARCHAR"), ("marke", "VARCHAR"),
        ("kategorie", "VARCHAR"), ("abteilung", "VARCHAR"), ("listenpreis", "DECIMAL(10,2)"),
        ("einstandspreis", "DECIMAL(12,4)"), ("sku", "VARCHAR"), ("lager_id", "VARCHAR")]),
    "PIM.RAW.PREISHISTORIE": (paths.PIM, "preishistorie.csv", [
        ("artikel_id", "VARCHAR"), ("gueltig_ab", "DATE"), ("listenpreis", "DECIMAL(10,2)")]),
    "LAGER.RAW.BESTAND": (paths.STOCK, "bestand_*.csv.gz", [
        ("datum", "DATE"), ("artikel_id", "VARCHAR"), ("lager_id", "VARCHAR"),
        ("bestand", "DECIMAL(9,0)")]),
    "RETOURE.RAW.RETOURE": (paths.RETURNS, "retoure.csv", [
        ("retoure_id", "VARCHAR"), ("bestell_id", "VARCHAR"), ("kunde_id", "VARCHAR"),
        ("artikel_id", "VARCHAR"), ("menge", "DECIMAL(4,0)"), ("grund_id", "VARCHAR"),
        ("lager_id", "VARCHAR"), ("retourdatum", "DATE"), ("retourwert", "DECIMAL(12,2)")]),
    "ALTSYSTEM.RAW.RECHNUNGSZEILE": (paths.LEGACY, "rechnungszeile.csv.gz", [
        ("invoice", "VARCHAR", "Invoice"), ("stockcode", "VARCHAR", "StockCode"),
        ("description", "VARCHAR", "Description"), ("quantity", "DECIMAL(9,0)", "Quantity"),
        ("invoicedate", "TIMESTAMP", "InvoiceDate"), ("price", "DECIMAL(12,2)", "Price"),
        ("customerid", "VARCHAR", "CustomerID"), ("country", "VARCHAR", "Country")]),
    "ALTSYSTEM.RAW.ARTIKELCODE": (paths.LEGACY, "artikelcode.csv", [
        ("stockcode", "VARCHAR", "StockCode"), ("bezeichnung", "VARCHAR", "Bezeichnung")]),
    "REFERENZ.RAW.LAGER": (paths.REFERENCE, "lager.csv", [
        ("lager_id", "VARCHAR"), ("bezeichnung", "VARCHAR"), ("breitengrad", "DECIMAL(9,6)"),
        ("laengengrad", "DECIMAL(9,6)")]),
    "REFERENZ.RAW.KANAL": (paths.REFERENCE, "kanal.csv", [
        ("kanal_id", "VARCHAR"), ("gefuehrt_von", "VARCHAR"), ("bezeichnung", "VARCHAR")]),
    "REFERENZ.RAW.RETOURENGRUND": (paths.REFERENCE, "retourengrund.csv", [
        ("grund_id", "VARCHAR"), ("bezeichnung", "VARCHAR"), ("obergruppe", "VARCHAR")]),
}
LATIN1 = {"ALTSYSTEM.RAW.ARTIKELCODE", "REFERENZ.RAW.RETOURENGRUND"}
WITH_SOURCE_FILE = {"SHOP.RAW.BESTELLUNG", "SHOP.RAW.BESTELLPOSITION", "CRM.RAW.KUNDE",
                    "LAGER.RAW.BESTAND"}

# Snowflake-Ausdrücke, die DuckDB anders schreibt (Muster, Ersatz)
TRANSLATIONS = [
    # Pfad in eine VARIANT-Spalte mit Typumwandlung: satz:date::DATE
    (r"\b([A-Za-z_]\w*(?:\.[A-Za-z_]\w*)?):([A-Za-z_]\w*)::\s*([A-Za-z_]+(?:\s*\(\s*\d+(?:\s*,\s*\d+)?\s*\))?)",
     r"CAST(\1->>'\2' AS \3)"),
    (r"\bTABLE\s*\(\s*GENERATOR\s*\(\s*ROWCOUNT\s*=>\s*(\d+)\s*\)\s*\)", r"range(\1)"),
    (r"\bSEQ[48]\s*\(\s*\)", "range"),
    (r"\b([A-Za-z_][\w$]*(?:\.[A-Za-z_][\w$]*){0,2})\.NEXTVAL\b", r"nextval('\1')"),
    (r"\bNUMBER\s*\(", "DECIMAL("),
    (r"(::\s*|\bAS\s+)NUMBER\b", r"\1DECIMAL(38,0)"),
    (r"\bTIMESTAMP_NTZ\b", "TIMESTAMP"),
    (r"(::\s*|\bAS\s+)VARIANT\b", r"\1JSON"),
    (r"\bDATEDIFF\s*\(\s*(year|quarter|month|week|day|hour|minute|second)s?\s*,", r"datediff('\1',"),
    (r"^\s*USE\s+(SCHEMA|DATABASE)\s+", "USE "),
    (r"^\s*DESC(RIBE)?\s+(TABLE|VIEW)\s+", "DESCRIBE "),
    (r"^\s*SHOW\s+(TABLES|VIEWS)\s+IN\s+(SCHEMA\s+|DATABASE\s+)?", "SHOW TABLES FROM "),
]
# Snowflake-Funktionen, die DuckDB nicht kennt, als Makros nachgebildet
MACROS = [
    "iff(c, a, b) AS CASE WHEN c THEN a ELSE b END",
    "nvl(a, b) AS coalesce(a, b)",
    "zeroifnull(x) AS coalesce(x, 0)",
    "div0(a, b) AS CASE WHEN b = 0 THEN 0 ELSE a / b END",
    "equal_null(a, b) AS (a IS NOT DISTINCT FROM b)",
    "dayofweekiso(d) AS isodow(d)",
    "weekiso(d) AS week(d)",
    "yearofweekiso(d) AS isoyear(d)",
    "to_date(x) AS CAST(x AS DATE)",
    "to_varchar(x) AS CAST(x AS VARCHAR)",
]
# Anweisungen, die nur in Snowflake Sinn ergeben und lokal übersprungen werden
SKIP = re.compile(r"^\s*(USE\s+(WAREHOUSE|ROLE|SECONDARY)|ALTER\s+(SESSION|WAREHOUSE|GIT)|"
                  r"GRANT|REVOKE|EXECUTE\s+IMMEDIATE|SHOW\s+GRANTS)\b", re.IGNORECASE)


# --------------------------------------------------------------------------
# Verbindung
# --------------------------------------------------------------------------
def connect(db_dir: Path = DEFAULT_DB_DIR, create: bool = False) -> duckdb.DuckDBPyConnection:
    """Öffnet DuckDB und hängt je Snowflake-Datenbank eine Datei an."""
    db_dir = Path(db_dir)
    if not create and not (db_dir / "shop.duckdb").exists():
        sys.exit(f"Keine lokale Datenbank in {db_dir}. Zuerst ausführen: "
                 f"python tag07_sql/local_duckdb.py load")
    db_dir.mkdir(parents=True, exist_ok=True)
    con = duckdb.connect()
    for catalog in CATALOGS:
        con.execute(f"ATTACH '{db_dir / (catalog.lower() + '.duckdb')}' AS {catalog}")
        if create and catalog != "ARBEIT":
            con.execute(f"CREATE SCHEMA IF NOT EXISTS {catalog}.RAW")
    # Snowflake sortiert NULL bei ASC ans Ende, bei DESC an den Anfang
    con.execute("SET default_null_order = 'Postgres'")
    for macro in MACROS:
        con.execute(f"CREATE OR REPLACE TEMP MACRO {macro}")
    con.execute("USE SHOP.RAW")
    return con


# --------------------------------------------------------------------------
# Laden
# --------------------------------------------------------------------------
def _files(folder: Path, pattern: str) -> list[str]:
    """Dateien eines Musters, leere Dateien (0 Byte) ausgenommen."""
    return [str(p) for p in sorted(folder.glob(pattern)) if p.stat().st_size > 0]


def load(db_dir: Path = DEFAULT_DB_DIR, preparation: bool = True) -> None:
    """Lädt daten/ in die Rohtabellen und führt die Vorbereitung aus."""
    start = time.time()
    db_dir = Path(db_dir)
    for catalog in CATALOGS:
        for suffix in (".duckdb", ".duckdb.wal"):
            (db_dir / (catalog.lower() + suffix)).unlink(missing_ok=True)
    con = connect(db_dir, create=True)

    for table, (folder, pattern, columns) in TABLES.items():
        files = _files(folder, pattern)
        source_file = table in WITH_SOURCE_FILE
        ddl = ", ".join(f"{c[0]} {c[1]}" for c in columns)
        ddl = ("quelldatei VARCHAR NOT NULL, " if source_file else "") + ddl
        con.execute(f"CREATE TABLE {table} ({ddl}, geladen_am TIMESTAMP)")
        select = ", ".join(f'CAST("{c[2] if len(c) > 2 else c[0]}" AS {c[1]})' for c in columns)
        if source_file:
            select = "replace(regexp_extract(filename, '[^/\\\\]+$'), '.gz', ''), " + select
        encoding = ", encoding = 'latin-1'" if table in LATIN1 else ""
        con.execute(
            f"INSERT INTO {table} SELECT {select}, current_localtimestamp() "
            f"FROM read_csv(?, delim = ';', header = true, quote = '\"', all_varchar = true, "
            f"filename = true{encoding})", [files])

    # Ereignisstrom: ein JSON-Satz je Zeile; quelldatei steht wie in Snowflake im Satz
    con.execute("CREATE TABLE WEB.RAW.EVENT (quelldatei VARCHAR NOT NULL, satz JSON, "
                "geladen_am TIMESTAMP)")
    event_files = _files(paths.WEB / "erstlieferung", "events_*.jsonl.gz") + \
        _files(paths.WEB, "nachlieferung_*.jsonl.gz")
    for path in event_files:
        name = Path(path).name.removesuffix(".gz")
        con.execute(
            "INSERT INTO WEB.RAW.EVENT SELECT ?, json_merge_patch(json, json_object('quelldatei', ?)), "
            "current_localtimestamp() FROM read_json_objects(?, format = 'newline_delimited')",
            [name, name, path])

    # Referenzdaten im JSON-Format
    con.execute("CREATE TABLE REFERENZ.RAW.FEIERTAG (land VARCHAR, satz JSON, geladen_am TIMESTAMP)")
    for country in ("ch", "gb"):
        con.execute("INSERT INTO REFERENZ.RAW.FEIERTAG SELECT ?, json, current_localtimestamp() "
                    "FROM read_json_objects(?, format = 'array')",
                    [country.upper(), str(paths.REFERENCE / f"feiertage_{country}_2025.json")])
    con.execute("CREATE TABLE REFERENZ.RAW.WECHSELKURS (satz JSON, geladen_am TIMESTAMP)")
    con.execute("INSERT INTO REFERENZ.RAW.WECHSELKURS SELECT json, current_localtimestamp() "
                "FROM read_json_objects(?, format = 'unstructured')",
                [str(paths.REFERENCE / "wechselkurs_gbp_2025.json")])
    for catalog in CATALOGS:
        if catalog != "ARBEIT":
            con.execute(f"CHECKPOINT {catalog}")

    print(f"Rohdaten geladen in {time.time() - start:.0f} s ({db_dir})")
    for table in list(TABLES) + ["WEB.RAW.EVENT", "REFERENZ.RAW.FEIERTAG", "REFERENZ.RAW.WECHSELKURS"]:
        rows = con.execute(f"SELECT count(*) FROM {table}").fetchone()[0]
        print(f"  {table:<32} {rows:>12,}".replace(",", "'"))
    if preparation:
        for name in PREPARATION:
            print(f"\nVorbereitung: {name}")
            errors = run_file(con, DAY_FOLDER / name, echo=False)
            if errors:
                sys.exit(f"{errors} Fehler in {name}")
            print("  fertig")
    con.execute("CHECKPOINT ARBEIT")
    con.close()


# --------------------------------------------------------------------------
# SQL zerlegen, übersetzen, ausführen
# --------------------------------------------------------------------------
def split_statements(text: str) -> list[tuple[int, str]]:
    """Zerlegt ein Skript in Anweisungen; liefert (Startzeile, Text ohne Kommentare)."""
    statements, current, line, start_line = [], [], 1, None
    i, n = 0, len(text)
    while i < n:
        ch = text[i]
        if ch == "-" and text.startswith("--", i):
            end = text.find("\n", i)
            i = n if end == -1 else end
            continue
        if ch == "/" and text.startswith("/*", i):
            end = text.find("*/", i + 2)
            end = n if end == -1 else end + 2
            line += text.count("\n", i, end)
            current.append(" ")
            i = end
            continue
        if ch in "'\"":
            j = i + 1
            while j < n:
                if text[j] == ch and text.startswith(ch * 2, j):
                    j += 2
                    continue
                if text[j] == ch:
                    break
                j += 1
            chunk = text[i:j + 1]
            if start_line is None:
                start_line = line
            current.append(chunk)
            line += chunk.count("\n")
            i = j + 1
            continue
        if ch == ";":
            statement = "".join(current).strip()
            if statement:
                statements.append((start_line, statement))
            current, start_line = [], None
            i += 1
            continue
        if ch == "\n":
            line += 1
        elif not ch.isspace() and start_line is None:
            start_line = line
        current.append(ch)
        i += 1
    statement = "".join(current).strip()
    if statement:
        statements.append((start_line, statement))
    return statements


def translate(statement: str) -> str | None:
    """Übersetzt Snowflake-Ausdrücke; None heisst: lokal überspringen."""
    if SKIP.match(statement):
        return None
    literals: list[str] = []

    def hide(match: re.Match) -> str:
        literals.append(match.group(0))
        return f"\x00{len(literals) - 1}\x00"

    code = re.sub(r"'(?:[^']|'')*'", hide, statement)
    for pattern, replacement in TRANSLATIONS:
        code = re.sub(pattern, replacement, code, flags=re.IGNORECASE)
    return re.sub(r"\x00(\d+)\x00", lambda m: literals[int(m.group(1))], code)


def _format(value) -> str:
    if value is None:
        return "NULL"
    if isinstance(value, bool):
        return "TRUE" if value else "FALSE"
    if isinstance(value, float):
        return f"{value:.10g}"
    if isinstance(value, (decimal.Decimal, dt.date, dt.datetime)):
        return str(value)
    return str(value)


def print_table(columns: list[str], rows: list[tuple], limit: int = 50) -> None:
    """Gibt ein Ergebnis als Tabelle aus, höchstens limit Zeilen."""
    if columns == ["explain_key", "explain_value"]:
        for row in rows:
            print(row[1])
        return
    shown = [[_format(v) for v in row] for row in rows[:limit]]
    widths = [max([len(c)] + [len(r[k]) for r in shown]) for k, c in enumerate(columns)]
    numeric = [all(isinstance(row[k], (int, float, decimal.Decimal)) and not isinstance(row[k], bool)
                   for row in rows[:limit] if row[k] is not None) for k in range(len(columns))]
    print("  " + " | ".join(c.upper().ljust(w) for c, w in zip(columns, widths)))
    print("  " + "-+-".join("-" * w for w in widths))
    for r in shown:
        print("  " + " | ".join(v.rjust(w) if num else v.ljust(w)
                                for v, w, num in zip(r, widths, numeric)))
    more = f", davon {limit} angezeigt" if len(rows) > limit else ""
    print(f"  ({len(rows)} Zeile{'n' if len(rows) != 1 else ''}{more})")


def execute(con: duckdb.DuckDBPyConnection, statement: str):
    """Führt eine Anweisung aus; liefert (Spalten, Zeilen) oder None."""
    translated = translate(statement)
    if translated is None:
        return None
    con.execute(translated)
    if con.description is None:
        return [], []
    return [d[0] for d in con.description], con.fetchall()


def run_file(con: duckdb.DuckDBPyConnection, path: Path, echo: bool = True,
             limit: int = 50) -> int:
    """Führt alle Anweisungen einer Datei aus; liefert die Zahl der Fehler."""
    errors = 0
    for number, (line, statement) in enumerate(
            split_statements(Path(path).read_text(encoding="utf-8")), start=1):
        head = " ".join(statement.split())[:70]
        try:
            result = execute(con, statement)
        except duckdb.Error as error:
            errors += 1
            print(f"\n[{number}] Zeile {line}: {head}")
            print(f"  FEHLER: {str(error).splitlines()[0]}")
            continue
        if not echo:
            continue
        print(f"\n[{number}] Zeile {line}: {head}")
        if result is None:
            print("  (nur in Snowflake nötig, lokal übersprungen)")
        elif result[0] and not _is_status(result[0]):
            print_table(*result, limit=limit)
        else:
            print("  ausgeführt")
    return errors


def _is_status(columns: list[str]) -> bool:
    """DuckDB meldet bei INSERT, UPDATE, CREATE eine Zählspalte statt Daten."""
    return columns in (["Count"], ["Success"])


def shell(con: duckdb.DuckDBPyConnection) -> None:
    """Einfache Eingabe: Anweisung tippen, mit Semikolon abschliessen."""
    print("SQL eingeben und mit ; abschliessen. Ende mit exit;")
    buffer = []
    while True:
        try:
            text = input("sql> " if not buffer else "...> ")
        except EOFError:
            break
        buffer.append(text)
        if not text.rstrip().endswith(";"):
            continue
        script, buffer = "\n".join(buffer), []
        if script.strip().rstrip(";").strip().lower() in ("exit", "quit"):
            break
        for _, statement in split_statements(script):
            try:
                result = execute(con, statement)
            except duckdb.Error as error:
                print(f"  FEHLER: {str(error).splitlines()[0]}")
                continue
            if result and result[0] and not _is_status(result[0]):
                print_table(*result)


def main() -> None:
    parser = argparse.ArgumentParser(description="Tag 7 lokal mit DuckDB")
    parser.add_argument("--db-dir", type=Path, default=DEFAULT_DB_DIR,
                        help="Ordner der Datenbankdateien (Standard: ausgabe/tag07_duckdb)")
    sub = parser.add_subparsers(dest="command", required=True)
    load_parser = sub.add_parser("load", help="daten/ laden und Vorbereitung ausführen")
    load_parser.add_argument("--skip-preparation", action="store_true",
                             help="nur Rohdaten laden, Vorbereitungsskripte nicht ausführen")
    run = sub.add_parser("run", help="SQL-Datei ausführen")
    run.add_argument("file", type=Path)
    run.add_argument("--limit", type=int, default=50, help="angezeigte Zeilen je Ergebnis")
    query = sub.add_parser("query", help="eine einzelne Abfrage ausführen")
    query.add_argument("sql")
    sub.add_parser("shell", help="Abfragen von Hand eingeben")
    args = parser.parse_args()

    if args.command == "load":
        load(args.db_dir, preparation=not args.skip_preparation)
        return
    con = connect(args.db_dir)
    if args.command == "run":
        errors = run_file(con, args.file, limit=args.limit)
        con.execute("CHECKPOINT ARBEIT")
        if errors:
            print(f"\n{errors} Anweisung(en) mit Fehler")
            sys.exit(1)
    elif args.command == "query":
        result = execute(con, args.sql)
        if result and result[0]:
            print_table(*result)
    else:
        shell(con)


if __name__ == "__main__":
    main()
