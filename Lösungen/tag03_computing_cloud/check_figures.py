"""Kontrollwerte für die Übungen von Tag 3.

Rechnet jede Zahl nach, die in den Aufgaben und Lösungen von Tag 3 steht,
und vergleicht sie mit dem Wert im Text. Aufruf aus dem Hauptordner des
Repositorys:

    uv run python "Lösungen/tag03_computing_cloud/check_figures.py"

Die Parquet-Dateien für «Lagerbestand sortieren» entstehen in einem
temporären Ordner und werden am Ende wieder gelöscht. Die Dauern im
Laufprotokoll von «Monatsbericht beschleunigen» sind keine Messung, sondern
folgen aus 0.05 s Wartezeit je Zugriff und 100 MB/s Übertragung; geprüft
wird, dass Zugriffe, Mengen und Dauern zueinander passen.
"""
from __future__ import annotations

import gzip
import math
import sys
import tempfile
import time
from datetime import date
from pathlib import Path

import pandas as pd
import pyarrow as pa
import pyarrow.csv as pacsv
import pyarrow.parquet as pq

sys.path.insert(0, str(Path(__file__).resolve().parents[2]))

from tools import paths  # noqa: E402
from tools.checks import check, finish  # noqa: E402
from tools.data import (  # noqa: E402
    event_files,
    read_articles,
    read_customers,
    read_event_file,
    read_events,
    read_exchange_rates,
    read_legacy_invoices,
    read_order_lines,
    read_orders,
    read_price_history,
    read_returns,
    read_stock,
    to_number,
)

KB = 1_000
MB = 1_000_000
WAIT = 0.05          # Sekunden Wartezeit je Zugriff über das Network
BANDWIDTH = 100      # MB je Sekunde
SNAPSHOTS = ["2025-03-15", "2025-07-15", "2025-11-15"]
CUSTOMER = "K099502"


def section(title: str) -> None:
    print(f"\n== {title} ==")


def unpacked_size(path: Path) -> int:
    """Grösse in Byte nach dem Entpacken."""
    if path.suffix == ".gz":
        with gzip.open(path, "rb") as file:
            return len(file.read())
    return path.stat().st_size


def pct(part: float, whole: float) -> float:
    return round(100 * part / whole, 1)


# ---------------------------------------------------------------------------
# Gemeinsame Grundlagen: Bestellungen, Positionen, Umsatz
# ---------------------------------------------------------------------------
orders = read_orders()
lines = read_order_lines()
lines["amount"] = to_number(lines["menge"]) * to_number(lines["einzelpreis"])
order_info = orders[["bestell_id", "status", "bestelldatum", "kunde_id"]].rename(
    columns={"status": "order_status"})
valid = lines.merge(order_info, on="bestell_id", how="inner")
not_cancelled = valid[valid["order_status"].ne("storniert")]
revenue_all = round(valid["amount"].sum(), 2)
revenue = round(not_cancelled["amount"].sum(), 2)
comma = not_cancelled["einzelpreis"].str.contains(",", regex=False)
revenue_without_comma = round(not_cancelled.loc[~comma, "amount"].sum(), 2)

# ---------------------------------------------------------------------------
section("Monatsbericht beschleunigen")
# ---------------------------------------------------------------------------
order_files = sorted(paths.SHOP_ORDERS.glob("*.csv"))
line_files = sorted(paths.SHOP_ORDER_LINES.glob("*.csv"))
shop_bytes = sum(f.stat().st_size for f in order_files + line_files)
check("Tagesdateien Bestellung und Position", len(order_files) + len(line_files), 730)
check("Tagesdateien zusammen, MB", round(shop_bytes / MB, 1), 6.4)
months = {f.name.split("_", 1)[1][:7] for f in order_files + line_files}
check("Monatsdateien statt Tagesdateien", 2 * len(months), 24)

legacy_path = paths.LEGACY / "rechnungszeile.csv.gz"
start = time.perf_counter()
legacy = read_legacy_invoices()
legacy_read = time.perf_counter() - start
legacy_packed = legacy_path.stat().st_size
legacy_unpacked = unpacked_size(legacy_path)
check("Altsystem gepackt, MB", round(legacy_packed / MB, 1), 7.2)
check("Altsystem entpackt, MB", round(legacy_unpacked / MB, 1), 45.0)
check("Rechnungszeilen Altsystem", len(legacy), 516_384)
check("Export lesen und entpacken, unter 2 s", legacy_read < 2.0, True)

shares = legacy["Country"].value_counts(normalize=True) * 100
check("Länderangaben im Altsystem", legacy["Country"].nunique(), 38)
check("Anteil United Kingdom, %", round(shares["United Kingdom"], 1), 91.3)
check("Anteil Germany, %", round(shares["Germany"], 1), 1.8)
check("Anteil France, %", round(shares["France"], 1), 1.6)
check("Anteil EIRE, %", round(shares["EIRE"], 1), 1.5)
rest = 100 - shares[["United Kingdom", "Germany", "France", "EIRE"]].sum()
check("übrige 34 Länderangaben, %", round(rest, 1), 3.8)
check("Gewinn bei Aufteilung nach Ländern höchstens", round(100 / shares["United Kingdom"], 1), 1.1)

start = time.perf_counter()
legacy_amount = to_number(legacy["Quantity"]) * to_number(legacy["Price"])
legacy_amount.groupby(legacy["InvoiceDate"].str[:7]).sum()
not_cancelled.groupby(not_cancelled["bestelldatum"].str[:7])["amount"].sum()
check("Monatswerte berechnen, unter 1 s", time.perf_counter() - start < 1.0, True)

daily_files = round(730 * WAIT + shop_bytes / MB / BANDWIDTH)
rate_calls = round(365 * WAIT)
check("Protokoll: Tagesdateien lesen, s", daily_files, 37)
check("Protokoll: Kurse abfragen, s", rate_calls, 18)
check("Protokoll: Zugriffe total", 730 + 365 + 1, 1_096)
check("Tagesdateien und Kurse zusammen, s", daily_files + rate_calls, 55)
check("Protokoll: Total rund, s", daily_files + rate_calls + 1 + 1, 57)
check("Daten des Berichts entpackt, MB", round((shop_bytes + legacy_unpacked) / MB), 51)
check("20 Dateien gleichzeitig, s", round(math.ceil(730 / 20) * WAIT), 2)

# ---------------------------------------------------------------------------
section("Beschlüsse einordnen")
# ---------------------------------------------------------------------------
stock = read_stock()
stock["month"] = stock["datum"].str[:7]
check("Zeilen Lagerbestand", len(stock), 1_782_501)
check("Artikel im Lagerbestand", stock["artikel_id"].nunique(), 4_993)
check("Lager", stock["lager_id"].nunique(), 10)
check("Lager je Artikel höchstens", stock.groupby("artikel_id")["lager_id"].nunique().max(), 1)
check("Tage mit Bestand", stock["datum"].nunique(), 357)
rows_per_month = stock["month"].value_counts()
check("Zeilen im Februar", rows_per_month["2025-02"], 129_818)
check("Zeilen je Monat, kleinster Wert", rows_per_month.min(), 129_818)
check("Zeilen je Monat, grösster Wert", rows_per_month.max(), 154_783)
warehouse_share = stock["lager_id"].value_counts(normalize=True) * 100
check("Lager mit kleinstem Anteil", warehouse_share.idxmin(), "L10")
check("kleinster Lageranteil, %", round(warehouse_share.min(), 1), 6.2)
check("Lager mit grösstem Anteil", warehouse_share.idxmax(), "L01")
check("grösster Lageranteil, %", round(warehouse_share.max(), 1), 13.4)
check("L01 gut doppelt so gross wie L10", warehouse_share.max() / warehouse_share.min() > 2, True)
check("Zeilen je Tag", int(stock.groupby("datum").size().unique()[0]), 4_993)

check("Umsatz mit Stornos, CHF", revenue_all, 5_039_685.59)
check("Umsatz ohne Stornos, CHF", revenue, 4_299_423.38)
check("Unterschied, CHF", round(revenue_all - revenue, 2), 740_262.21)
check("Unterschied, %", pct(revenue_all - revenue, revenue_all), 14.7)

# ---------------------------------------------------------------------------
section("Dashboard vorberechnen")
# ---------------------------------------------------------------------------
orders_nc = orders[orders["status"].ne("storniert")].copy()
orders_nc["month"] = orders_nc["bestelldatum"].str[:7]
not_cancelled = not_cancelled.assign(month=not_cancelled["bestelldatum"].str[:7])
order_value = not_cancelled.groupby(["month", "bestell_id"])["amount"].sum()
monthly = pd.DataFrame({
    "revenue": not_cancelled.groupby("month")["amount"].sum().round(2),
    "orders": orders_nc.groupby("month").size(),
    "largest": order_value.groupby(level="month").max().round(2),
    "customers": orders_nc.groupby("month")["kunde_id"].nunique(),
})
monthly["avg_order"] = (monthly["revenue"] / monthly["orders"]).round(2)
expected_monthly = {  # Umsatz, Bestellungen, Ø Bestellwert, grösste Bestellung, Kunden
    "2025-01": (238_499.51, 2_822, 84.51, 1_001.00, 2_773),
    "2025-02": (223_031.47, 2_586, 86.25, 1_094.00, 2_549),
    "2025-03": (277_673.41, 3_158, 87.93, 1_275.33, 3_102),
    "2025-04": (267_887.86, 3_215, 83.32, 955.00, 3_144),
    "2025-05": (289_718.90, 3_390, 85.46, 973.46, 3_309),
    "2025-06": (308_897.70, 3_633, 85.03, 1_115.74, 3_522),
    "2025-07": (356_169.55, 4_035, 88.27, 1_228.99, 3_921),
    "2025-08": (372_726.39, 4_197, 88.81, 1_004.49, 4_074),
    "2025-09": (411_079.66, 4_565, 90.05, 1_283.49, 4_431),
    "2025-10": (464_444.43, 5_119, 90.73, 1_341.49, 4_926),
    "2025-11": (489_942.67, 5_819, 84.20, 1_054.98, 5_505),
    "2025-12": (599_351.83, 6_914, 86.69, 1_347.29, 6_398),
}
for month, (rev, n_orders, avg, largest, n_customers) in expected_monthly.items():
    row = monthly.loc[month]
    check(f"{month} Umsatz", round(row["revenue"], 2), rev)
    check(f"{month} Bestellungen", int(row["orders"]), n_orders)
    check(f"{month} Ø Bestellwert", round(row["avg_order"], 2), avg)
    check(f"{month} grösste Bestellung", round(row["largest"], 2), largest)
    check(f"{month} verschiedene Kunden", int(row["customers"]), n_customers)

check("Jahreszeile Umsatz", round(monthly["revenue"].sum(), 2), 4_299_423.38)
check("Jahreszeile Bestellungen", int(monthly["orders"].sum()), 49_453)
check("Jahreszeile Ø Bestellwert (Mittel der Monate)", round(monthly["avg_order"].mean(), 2), 86.77)
check("Jahreszeile grösste Bestellung (grösster Monatswert)", round(monthly["largest"].max(), 2), 1_347.29)
check("Jahreszeile Kunden (Summe der Monate)", int(monthly["customers"].sum()), 47_654)
check("grösste Bestellung des Jahres", round(order_value.max(), 2), 1_347.29)
check("grösste Bestellung im Dezember", monthly["largest"].idxmax(), "2025-12")
customers_year = orders_nc["kunde_id"].nunique()
check("verschiedene Kunden im Jahr", customers_year, 38_847)
check("Mehrfachzählungen", int(monthly["customers"].sum()) - customers_year, 8_807)
check("Mehrfachzählungen, % des richtigen Werts",
      pct(int(monthly["customers"].sum()) - customers_year, customers_year), 22.7)
check("Ø Bestellwert im Jahr", round(revenue / len(orders_nc), 2), 86.94)
check("Dezember mehr als doppelt so viele Bestellungen wie Januar",
      monthly.loc["2025-12", "orders"] > 2 * monthly.loc["2025-01", "orders"], True)

# ---------------------------------------------------------------------------
section("Vorfälle zuordnen")
# ---------------------------------------------------------------------------
crm_last = read_customers("2025-11-15")
check("Zeilen CRM-Abzug 15.11.", len(crm_last), 94_082)
check("Abzug enthält Name, E-Mail und Ort",
      {"name", "email", "ort"} <= set(crm_last.columns), True)
check("Zeilen Lagerbestand November", rows_per_month["2025-11"], 144_797)

# ---------------------------------------------------------------------------
section("Löschbegehren umsetzen")
# ---------------------------------------------------------------------------
footprint = []  # (Quelle, Datei, Zeilen des Kunden, Zeilen der Datei, Byte)
for path in sorted(paths.CRM.glob("kunde_*.csv.gz")):
    table = pd.read_csv(path, sep=";", dtype=str)
    hits = int((table["kunde_id"] == CUSTOMER).sum())
    if hits:
        footprint.append(("crm", path, hits, len(table), path.stat().st_size))
customer_orders = set()
for path in order_files:
    if path.stat().st_size == 0:
        continue
    table = pd.read_csv(path, sep=";", dtype=str)
    mask = table["kunde_id"] == CUSTOMER
    if mask.any():
        customer_orders |= set(table.loc[mask, "bestell_id"])
        footprint.append(("order", path, int(mask.sum()), len(table), path.stat().st_size))
for path in line_files:
    table = pd.read_csv(path, sep=";", dtype=str)
    mask = table["bestell_id"].isin(customer_orders)
    if mask.any():
        footprint.append(("line", path, int(mask.sum()), len(table), path.stat().st_size))
returns_path = paths.RETURNS / "retoure.csv"
returns = read_returns()
hits = int((returns["kunde_id"] == CUSTOMER).sum())
if hits:
    footprint.append(("return", returns_path, hits, len(returns), returns_path.stat().st_size))
for path in event_files(include_late=True):
    events = read_event_file(path)
    hits = sum(1 for event in events if event.get("kunde_id") == CUSTOMER)
    if hits:
        footprint.append(("web", path, hits, len(events), path.stat().st_size))

expected_footprint = {
    "crm": (3, 3, 262_878, 6_698),
    "order": (4, 4, 685, 39),
    "line": (4, 7, 970, 35),
    "return": (1, 1, 8_581, 499),
    "web": (5, 67, 62_909, 2_724),
}
for source, (n_files, n_hits, n_rows, size_kb) in expected_footprint.items():
    part = [entry for entry in footprint if entry[0] == source]
    check(f"{source}: Dateien", len(part), n_files)
    check(f"{source}: Zeilen des Kunden", sum(e[2] for e in part), n_hits)
    check(f"{source}: Zeilen in diesen Dateien", sum(e[3] for e in part), n_rows)
    check(f"{source}: Grösse, KB", round(sum(e[4] for e in part) / KB), size_kb)
check("Fundstellen: Dateien", len(footprint), 17)
check("Fundstellen: Zeilen des Kunden", sum(e[2] for e in footprint), 82)
check("Fundstellen: Zeilen in diesen Dateien", sum(e[3] for e in footprint), 336_023)
check("Fundstellen: Grösse, KB", round(sum(e[4] for e in footprint) / KB), 9_995)
check("Fundstellen: Grösse, MB", round(sum(e[4] for e in footprint) / MB), 10)

# ---------------------------------------------------------------------------
section("Lagerbestand sortieren")
# ---------------------------------------------------------------------------
stock_files = sorted(paths.STOCK.glob("bestand_*.csv.gz"))
schema = pa.schema([("datum", pa.date32()), ("artikel_id", pa.string()),
                    ("lager_id", pa.string()), ("bestand", pa.int32())])
convert = pacsv.ConvertOptions(column_types={field.name: field.type for field in schema})
parse = pacsv.ParseOptions(delimiter=";")
columns = ["datum", "artikel_id", "lager_id", "bestand"]

check("CSV nach Datum und Artikel sortiert",
      stock[["datum", "artikel_id"]].equals(
          stock[["datum", "artikel_id"]].sort_values(["datum", "artikel_id"]).reset_index(drop=True)),
      True)
check("Zeilen je Artikel", int(stock.groupby("artikel_id").size().unique()[0]), 357)
dates_per_month = stock.groupby("month")["datum"].nunique()
check("Daten je Row Group, kleinster Wert", dates_per_month.min(), 26)
check("Daten je Row Group, grösster Wert", dates_per_month.max(), 31)


def column_sizes(meta) -> dict[str, int]:
    """Byte je Spalte über alle Row Groups."""
    sizes = dict.fromkeys(columns, 0)
    for rg in range(meta.num_row_groups):
        group = meta.row_group(rg)
        for i in range(group.num_columns):
            sizes[group.column(i).path_in_schema] += group.column(i).total_compressed_size
    return sizes


def row_groups_with(meta, column: str, value) -> int:
    """Row Groups, deren Bereich in der Spalte den Wert enthalten kann."""
    hits = 0
    for rg in range(meta.num_row_groups):
        group = meta.row_group(rg)
        stats = {group.column(i).path_in_schema: group.column(i).statistics for i in range(4)}
        if stats[column].min <= value <= stats[column].max:
            hits += 1
    return hits


with tempfile.TemporaryDirectory() as tmp:
    # Datei wie in der Aufgabe: eine Row Group je Monat, nach Datum und Artikel sortiert
    by_date = Path(tmp) / "bestand_2025.parquet"
    writer = pq.ParquetWriter(by_date, schema)  # Snappy, Statistiken
    for path in stock_files:
        writer.write_table(pacsv.read_csv(path, parse_options=parse, convert_options=convert).cast(schema))
    writer.close()

    meta = pq.ParquetFile(by_date).metadata
    file_size = by_date.stat().st_size
    check("Parquet-Datei, KB", round(file_size / KB), 5_280)
    check("Parquet-Zeilen", meta.num_rows, 1_782_501)
    check("Row Groups", meta.num_row_groups, 12)

    expected_rows = [154_783, 129_818, 149_790, 144_797, 154_783, 149_790,
                     149_790, 154_783, 144_797, 154_783, 144_797, 149_790]
    month_ends = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]
    for rg in range(meta.num_row_groups):
        group = meta.row_group(rg)
        stats = {group.column(i).path_in_schema: group.column(i).statistics for i in range(4)}
        check(f"RG {rg + 1} Zeilen", group.num_rows, expected_rows[rg])
        check(f"RG {rg + 1} datum von bis", (stats["datum"].min, stats["datum"].max),
              (date(2025, rg + 1, 1), date(2025, rg + 1, month_ends[rg])))
        check(f"RG {rg + 1} artikel_id von bis", (stats["artikel_id"].min, stats["artikel_id"].max),
              ("A00005", "A29120"))
        check(f"RG {rg + 1} lager_id von bis", (stats["lager_id"].min, stats["lager_id"].max),
              ("L01", "L10"))

    sizes = column_sizes(meta)
    check("Spalte datum, KB", round(sizes["datum"] / KB, 1), 8.6)
    check("Spalte artikel_id, KB", round(sizes["artikel_id"] / KB, 1), 3_172.8)
    check("Spalte lager_id, KB", round(sizes["lager_id"] / KB, 1), 900.5)
    check("Spalte bestand, KB", round(sizes["bestand"] / KB, 1), 1_192.5)

    december = meta.row_group(11)
    q1 = sum(december.column(i).total_compressed_size for i in range(4)
             if december.column(i).path_in_schema in ("datum", "lager_id", "bestand"))
    q2 = sizes["datum"] + sizes["artikel_id"] + sizes["bestand"]
    check("Q1 Row Groups", row_groups_with(meta, "datum", date(2025, 12, 31)), 1)
    check("Q2 Row Groups", row_groups_with(meta, "artikel_id", "A00005"), 12)
    check("Q1 liest, KB", round(q1 / KB), 190)
    check("Q1 Anteil, %", pct(q1, file_size), 3.6)
    check("Q2 liest, KB", round(q2 / KB), 4_374)
    check("Q2 Anteil, %", pct(q2, file_size), 82.8)

    q1_table = pq.read_table(by_date, columns=["datum", "lager_id", "bestand"],
                             filters=[("datum", "=", date(2025, 12, 31))]).to_pandas()
    check("Q1 Ergebniszeilen", q1_table["lager_id"].nunique(), 10)
    q2_table = pq.read_table(by_date, columns=["datum", "artikel_id", "bestand"],
                             filters=[("artikel_id", "=", "A00005")]).to_pandas()
    check("Q2 Ergebniszeilen", len(q2_table), 357)

    # Vorschläge A und B: dieselben Zeilen nach Artikel und Datum sortiert, zwölf Row Groups
    by_article = Path(tmp) / "bestand_2025_artikel.parquet"
    table = pq.read_table(by_date).sort_by([("artikel_id", "ascending"), ("datum", "ascending")])
    pq.write_table(table, by_article, row_group_size=math.ceil(table.num_rows / 12))
    meta_a = pq.ParquetFile(by_article).metadata
    sizes_a = column_sizes(meta_a)
    check("nach Artikel: Row Groups", meta_a.num_row_groups, 12)
    check("nach Artikel: Q2 liest Row Groups", row_groups_with(meta_a, "artikel_id", "A00005"), 1)
    check("nach Artikel: Q1 liest Row Groups", row_groups_with(meta_a, "datum", date(2025, 12, 31)), 12)
    check("nach Artikel: Datei, KB", round(by_article.stat().st_size / KB), 772)
    check("nach Artikel: Spalte artikel_id rund, KB", round(sizes_a["artikel_id"] / KB), 46)
    check("nach Artikel: Spalte datum rund, KB", round(sizes_a["datum"] / KB, -1), 480)

# ---------------------------------------------------------------------------
section("Zonenplan prüfen")
# ---------------------------------------------------------------------------
empty = [f.name for f in order_files if f.stat().st_size == 0]
check("leere Tagesdatei", empty, ["bestellung_2025-02-12.csv"])
lines_0212 = pd.read_csv(paths.SHOP_ORDER_LINES / "bestellposition_2025-02-12.csv", sep=";", dtype=str)
check("Positionen am 12.2.", len(lines_0212), 124)
check("davon ohne Bestellung", int((~lines_0212["bestell_id"].isin(orders["bestell_id"])).sum()), 124)
check("Positionen mit Dezimalkomma", int(lines["einzelpreis"].str.contains(",", regex=False).sum()), 12)

events = read_events(include_late=True)
check("Event-Dubletten", int(events["event_id"].duplicated().sum()), 1_500)
unique_events = events.drop_duplicates("event_id")
check("Events nach dem Ladeschnitt", int((unique_events["zeitpunkt_utc"] >= "2026-01-01").sum()), 250)

known_customers = set(read_customers()["kunde_id"])
missing = orders[~orders["kunde_id"].isin(known_customers)].copy()
missing["day"] = missing["bestelldatum"].str[:10]
check("Bestellungen ohne Stammsatz", len(missing), 1_495)
outside = missing["kunde_id"] > "K100000"
check("Nummernkreis CRM", (min(known_customers), max(known_customers)), ("K000001", "K100000"))
check("Nummern ausserhalb des Nummernkreises", int(outside.sum()), 30)
late = missing[~outside]
check("übrige Bestellungen ohne Stammsatz", len(late), 1_465)
check("diese vom 17.11. bis 31.12.", (late["day"].min(), late["day"].max()), ("2025-11-17", "2025-12-31"))

check("Umsatzbericht ohne Kommazeilen, CHF", revenue_without_comma, 4_298_437.86)
check("Differenz, CHF", round(revenue - revenue_without_comma, 2), 985.52)

# ---------------------------------------------------------------------------
section("Zielarchitektur skizzieren und ADR-Entwürfe vergleichen")
# ---------------------------------------------------------------------------
check("Bestellungen", len(orders), 58_110)
check("Bestellpositionen", len(lines), 84_310)
per_day = orders.groupby(orders["bestelldatum"].str[:10]).size()
check("Bestellungen je Tag, kleinster Wert", per_day.min(), 83)
check("Bestellungen je Tag, grösster Wert", per_day.max(), 304)
crm_rows = [len(read_customers(s)) for s in SNAPSHOTS]
check("CRM-Abzüge, Zeilen", crm_rows, [81_232, 87_564, 94_082])
check("Artikel im PIM", len(read_articles()), 29_120)
check("Preiseinträge", len(read_price_history()), 49_429)
check("Retouren", len(returns), 8_581)
check("Retouren nach dem Ladeschnitt", int((returns["retourdatum"] >= "2026-01-01").sum()), 224)
rates_2025 = [d for d in read_exchange_rates()["rates"] if d.startswith("2025")]
check("Kurse GBP/CHF 2025", len(rates_2025), 255)

first = list(event_files(include_late=False))
first_events = events[~events["quelldatei"].str.startswith("nachlieferung")]
check("Micro-Batches", len(first), 73)
check("Events der Erstlieferung", len(first_events), 818_607)
days_per_batch = first_events.groupby("quelldatei")["zeitpunkt_utc"].apply(lambda s: s.str[:10].nunique())
check("Tage je Micro-Batch", (int(days_per_batch.min()), int(days_per_batch.max())), (5, 5))
check("Events der Nachlieferungen", len(events) - len(first_events), 11_550)
check("Web-Micro-Batches entpackt, MB", round(sum(unpacked_size(f) for f in first) / MB, 1), 225.0)

delivery_files = [f for f in paths.DATA.rglob("*") if f.is_file() and f.name != "LIESMICH.md"]
check("alle Lieferungen gespeichert, MB", round(sum(f.stat().st_size for f in delivery_files) / MB, 1), 69.5)
check("alle Lieferungen entpackt, MB", round(sum(unpacked_size(f) for f in delivery_files) / MB, 1), 358.9)

finish()
