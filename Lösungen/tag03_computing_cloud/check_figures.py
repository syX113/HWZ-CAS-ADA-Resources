"""Kontrollwerte für die Übungen von Tag 3.

Rechnet jede Zahl nach, die in den Aufgaben und Lösungen von Tag 3 steht,
und vergleicht sie mit dem Wert im Text. Aufruf aus dem Hauptordner des
Repositorys:

    uv run python "Lösungen/tag03_computing_cloud/check_figures.py"

Die Parquet-Datei für «Leseweg vorhersagen» entsteht in einem temporären
Ordner und wird am Ende wieder gelöscht.
"""
from __future__ import annotations

import gzip
import math
import sys
import tempfile
import time
from datetime import date, timedelta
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


def read_lines(path: Path) -> list[str]:
    """Zeilen einer Datei, gepackt oder ungepackt."""
    if path.suffix == ".gz":
        with gzip.open(path, "rt", encoding="utf-8") as file:
            return file.read().splitlines()
    return path.read_text(encoding="utf-8").splitlines()


def data_rows(path: Path) -> int:
    """Datenzeilen einer Datei: CSV ohne Kopfzeile, JSON Lines alle."""
    lines = [line for line in read_lines(path) if line.strip()]
    return len(lines) - 1 if ".csv" in path.name else len(lines)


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
section("Cluster-Vorschlag prüfen")
# ---------------------------------------------------------------------------
order_files = sorted(paths.SHOP_ORDERS.glob("*.csv"))
line_files = sorted(paths.SHOP_ORDER_LINES.glob("*.csv"))
shop_bytes = sum(f.stat().st_size for f in order_files + line_files)
check("Tagesdateien Bestellung und Position", len(order_files) + len(line_files), 730)
check("Tagesdateien zusammen, MB", round(shop_bytes / MB, 1), 6.4)

legacy_path = paths.LEGACY / "rechnungszeile.csv.gz"
legacy = read_legacy_invoices()
check("Altsystem gepackt, MB", round(legacy_path.stat().st_size / MB, 1), 7.2)
check("Altsystem entpackt, MB", round(unpacked_size(legacy_path) / MB, 1), 45.0)
check("Rechnungszeilen Altsystem", len(legacy), 516_384)

shares = legacy["Country"].value_counts(normalize=True) * 100
check("Länderangaben im Altsystem", legacy["Country"].nunique(), 38)
check("Anteil United Kingdom, %", round(shares["United Kingdom"], 1), 91.3)
check("Anteil Germany, %", round(shares["Germany"], 1), 1.8)
check("Anteil France, %", round(shares["France"], 1), 1.6)
check("Anteil EIRE, %", round(shares["EIRE"], 1), 1.5)
rest = 100 - shares[["United Kingdom", "Germany", "France", "EIRE"]].sum()
check("übrige 34 Länderangaben, %", round(rest, 1), 3.8)
check("Gewinn bei Aufteilung nach Ländern höchstens", round(100 / shares["United Kingdom"], 1), 1.1)

rates = read_exchange_rates()["rates"]
rates_2025 = sorted(d for d in rates if d.startswith("2025"))
check("Kurse für 2025", len(rates_2025), 255)

start = time.perf_counter()
legacy_amount = to_number(legacy["Quantity"]) * to_number(legacy["Price"])
legacy_month = legacy["InvoiceDate"].str[:7]
legacy_amount.groupby(legacy_month).sum()
not_cancelled.groupby(not_cancelled["bestelldatum"].str[:7])["amount"].sum()
elapsed = time.perf_counter() - start
check("Rechnen allein unter 1 s", elapsed < 1.0, True)

accesses = 730 + 365 + 1
check("Zugriffe heute", accesses, 1_096)
check("Warten heute, s", round(accesses * 0.05, 1), 54.8)
check("Datenmenge Shop und Altsystem, MB",
      round((shop_bytes + legacy_path.stat().st_size) / MB, 1), 13.6)
check("Übertragung bei 100 MB/s, s",
      round((shop_bytes + legacy_path.stat().st_size) / MB / 100, 2), 0.14)
check("Zugriffe mit Monatsdateien", 24 + 1 + 1, 26)
check("Warten mit Monatsdateien, s", round(26 * 0.05, 1), 1.3)
check("Runden bei 20 gleichzeitigen Zugriffen", math.ceil(730 / 20), 37)

# ---------------------------------------------------------------------------
section("Beschlüsse einordnen")
# ---------------------------------------------------------------------------
stock = read_stock()
stock["month"] = stock["datum"].str[:7]
check("Zeilen Lagerbestand", len(stock), 1_782_501)
check("Artikel im Lagerbestand", stock["artikel_id"].nunique(), 4_993)
check("Lager", stock["lager_id"].nunique(), 10)
check("Lager je Artikel höchstens", stock.groupby("artikel_id")["lager_id"].nunique().max(), 1)
check("Lagertage", stock["datum"].nunique(), 357)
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
check("Tagesdateien bei Ablage je Tag", stock["datum"].nunique(), 357)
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
monthly = pd.DataFrame({
    "revenue": not_cancelled.groupby("month")["amount"].sum().round(2),
    "orders": orders_nc.groupby("month").size(),
    "customers": orders_nc.groupby("month")["kunde_id"].nunique(),
})
monthly["avg_order"] = (monthly["revenue"] / monthly["orders"]).round(2)
expected_monthly = {
    "2025-01": (238_499.51, 2_822, 2_773, 84.51),
    "2025-02": (223_031.47, 2_586, 2_549, 86.25),
    "2025-03": (277_673.41, 3_158, 3_102, 87.93),
    "2025-04": (267_887.86, 3_215, 3_144, 83.32),
    "2025-05": (289_718.90, 3_390, 3_309, 85.46),
    "2025-06": (308_897.70, 3_633, 3_522, 85.03),
    "2025-07": (356_169.55, 4_035, 3_921, 88.27),
    "2025-08": (372_726.39, 4_197, 4_074, 88.81),
    "2025-09": (411_079.66, 4_565, 4_431, 90.05),
    "2025-10": (464_444.43, 5_119, 4_926, 90.73),
    "2025-11": (489_942.67, 5_819, 5_505, 84.20),
    "2025-12": (599_351.83, 6_914, 6_398, 86.69),
}
for month, (rev, n_orders, n_customers, avg) in expected_monthly.items():
    row = monthly.loc[month]
    check(f"{month} Umsatz", round(row["revenue"], 2), rev)
    check(f"{month} Bestellungen", int(row["orders"]), n_orders)
    check(f"{month} verschiedene Kunden", int(row["customers"]), n_customers)
    check(f"{month} Ø Bestellwert", round(row["avg_order"], 2), avg)

check("Jahreszeile Umsatz", round(monthly["revenue"].sum(), 2), 4_299_423.38)
check("Jahreszeile Bestellungen", int(monthly["orders"].sum()), 49_453)
check("Jahreszeile Kunden (Summe der Monate)", int(monthly["customers"].sum()), 47_654)
check("Jahreszeile Ø Bestellwert (Mittel der Monate)", round(monthly["avg_order"].mean(), 2), 86.77)
customers_year = orders_nc["kunde_id"].nunique()
check("verschiedene Kunden im Jahr", customers_year, 38_847)
check("Mehrfachzählungen", int(monthly["customers"].sum()) - customers_year, 8_807)
check("Mehrfachzählungen, %", pct(int(monthly["customers"].sum()) - customers_year, customers_year), 22.7)
check("Ø Bestellwert im Jahr", round(revenue / len(orders_nc), 2), 86.94)
check("Dezember mehr als doppelt so viele Bestellungen wie Januar",
      monthly.loc["2025-12", "orders"] > 2 * monthly.loc["2025-01", "orders"], True)
check("Rechenzeit je Aufruf, s", 45 * 21 * 30, 28_350)
check("Rechenzeit je Aufruf, h", round(45 * 21 * 30 / 3600, 1), 7.9)
check("Rechenzeit Vorberechnung, s", 30 * 30, 900)
check("Faktor", round(28_350 / 900, 1), 31.5)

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
section("Leseweg vorhersagen")
# ---------------------------------------------------------------------------
stock_files = sorted(paths.STOCK.glob("bestand_*.csv.gz"))
schema = pa.schema([("datum", pa.date32()), ("artikel_id", pa.string()),
                    ("lager_id", pa.string()), ("bestand", pa.int32())])
convert = pacsv.ConvertOptions(column_types={field.name: field.type for field in schema})
parse = pacsv.ParseOptions(delimiter=";")

check("CSV nach Datum und Artikel sortiert",
      stock[["datum", "artikel_id"]].equals(
          stock[["datum", "artikel_id"]].sort_values(["datum", "artikel_id"]).reset_index(drop=True)),
      True)

with tempfile.TemporaryDirectory() as tmp:
    parquet_path = Path(tmp) / "bestand_2025.parquet"
    writer = pq.ParquetWriter(parquet_path, schema)  # Snappy, Statistiken
    for path in stock_files:
        writer.write_table(pacsv.read_csv(path, parse_options=parse, convert_options=convert).cast(schema))
    writer.close()

    meta = pq.ParquetFile(parquet_path).metadata
    file_size = parquet_path.stat().st_size
    check("Parquet-Datei, KB", round(file_size / KB), 5_280)
    check("Parquet-Zeilen", meta.num_rows, 1_782_501)
    check("Row Groups", meta.num_row_groups, 12)
    check("Footer, KB", round(meta.serialized_size / KB, 1), 5.5)

    columns = ["datum", "artikel_id", "lager_id", "bestand"]
    chunk_bytes = {c: [] for c in columns}
    expected_rg = [  # Zeilen, KB datum, artikel_id, lager_id, bestand
        (154_783, 0.7, 274.6, 78.2, 97.7), (129_818, 0.6, 233.9, 65.6, 82.0),
        (149_790, 0.7, 266.4, 75.7, 94.6), (144_797, 0.7, 258.3, 73.2, 91.5),
        (154_783, 0.7, 274.6, 78.2, 97.7), (149_790, 0.7, 266.4, 75.7, 94.6),
        (149_790, 0.7, 266.4, 75.7, 94.6), (154_783, 0.7, 274.6, 78.2, 97.7),
        (144_797, 0.7, 258.3, 73.2, 109.6), (154_783, 0.7, 274.6, 78.2, 112.1),
        (144_797, 0.7, 258.3, 73.2, 107.1), (149_790, 0.7, 266.4, 75.7, 113.3),
    ]
    month_ends = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]
    for rg in range(meta.num_row_groups):
        group = meta.row_group(rg)
        exp_rows, *exp_kb = expected_rg[rg]
        check(f"RG {rg + 1} Zeilen", group.num_rows, exp_rows)
        stats = {group.column(i).path_in_schema: group.column(i).statistics for i in range(4)}
        check(f"RG {rg + 1} datum von bis", (stats["datum"].min, stats["datum"].max),
              (date(2025, rg + 1, 1), date(2025, rg + 1, month_ends[rg])))
        check(f"RG {rg + 1} artikel_id von bis", (stats["artikel_id"].min, stats["artikel_id"].max),
              ("A00005", "A29120"))
        check(f"RG {rg + 1} lager_id von bis", (stats["lager_id"].min, stats["lager_id"].max),
              ("L01", "L10"))
        for i, column in enumerate(columns):
            size = group.column(i).total_compressed_size
            chunk_bytes[column].append(size)
            check(f"RG {rg + 1} {column}, KB", round(size / KB, 1), exp_kb[i])
    totals = {c: sum(v) for c, v in chunk_bytes.items()}
    check("Total datum, KB", round(totals["datum"] / KB, 1), 8.6)
    check("Total artikel_id, KB", round(totals["artikel_id"] / KB, 1), 3_172.8)
    check("Total lager_id, KB", round(totals["lager_id"] / KB, 1), 900.5)
    check("Total bestand, KB", round(totals["bestand"] / KB, 1), 1_192.5)

    q1 = chunk_bytes["datum"][11] + chunk_bytes["lager_id"][11] + chunk_bytes["bestand"][11]
    q2 = totals["datum"] + totals["artikel_id"] + totals["bestand"]
    check("Q1 liest, KB", round(q1 / KB), 190)
    check("Q1 Anteil, %", pct(q1, file_size), 3.6)
    check("Q2 liest, KB", round(q2 / KB), 4_374)
    check("Q2 Anteil, %", pct(q2, file_size), 82.8)

    q1_table = pq.read_table(parquet_path, columns=["datum", "lager_id", "bestand"],
                             filters=[("datum", "=", date(2025, 12, 31))]).to_pandas()
    q1_result = q1_table.groupby("lager_id")["bestand"].sum()
    check("Q1 Ergebniszeilen", len(q1_result), 10)
    check("Q1 Bestand total", int(q1_result.sum()), 79_024)
    q2_table = pq.read_table(parquet_path, columns=["datum", "artikel_id", "bestand"],
                             filters=[("artikel_id", "=", "A00005")]).to_pandas()
    check("Q2 Ergebniszeilen", len(q2_table), 357)

    dates_per_rg = stock.groupby("month")["datum"].nunique()
    check("Daten je Row Group, kleinster Wert", dates_per_rg.min(), 26)
    check("Daten je Row Group, grösster Wert", dates_per_rg.max(), 31)
    check("Bit je Artikelnummer", math.ceil(math.log2(4_993)), 13)
    check("Bit je Lagernummer", math.ceil(math.log2(10)), 4)
    check("154'783 × 13 Bit, KB", round(154_783 * 13 / 8 / KB), 252)
    check("154'783 × 4 Bit, KB", round(154_783 * 4 / 8 / KB), 77)

december = paths.STOCK / "bestand_2025-12.csv.gz"
check("CSV Dezember gepackt, KB", round(december.stat().st_size / KB), 652)
check("CSV Dezember entpackt, KB", round(unpacked_size(december) / KB), 3_735)
check("CSV Jahr gepackt, KB", round(sum(f.stat().st_size for f in stock_files) / KB), 7_691)
check("CSV Jahr entpackt, KB", round(sum(unpacked_size(f) for f in stock_files) / KB), 44_299)

# ---------------------------------------------------------------------------
section("Zonenplan prüfen")
# ---------------------------------------------------------------------------
empty = [f.name for f in order_files if f.stat().st_size == 0]
check("leere Tagesdatei", empty, ["bestellung_2025-02-12.csv"])
lines_0212 = pd.read_csv(paths.SHOP_ORDER_LINES / "bestellposition_2025-02-12.csv", sep=";", dtype=str)
check("Positionen am 12.2.", len(lines_0212), 124)
check("davon ohne Bestellung", int((~lines_0212["bestell_id"].isin(orders["bestell_id"])).sum()), 124)
check("Positionen ohne Bestellung insgesamt",
      int((~lines["bestell_id"].isin(orders["bestell_id"])).sum()), 141)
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
check("verschiedene Kundennummern dieser Bestellungen", late["kunde_id"].nunique(), 1_134)

all_days = [date(2025, 1, 1) + timedelta(days=i) for i in range(365)]
no_rate = [d for d in all_days if d.isoformat() not in rates]
weekend = [d for d in no_rate if d.weekday() >= 5]
weekdays = [d.isoformat() for d in no_rate if d.weekday() < 5]
check("Tage ohne Kurs", len(no_rate), 110)
check("davon an Wochenenden", len(weekend), 104)
check("übrige Tage ohne Kurs", weekdays,
      ["2025-01-01", "2025-04-18", "2025-04-21", "2025-05-01", "2025-12-25", "2025-12-26"])

check("Umsatzbericht ohne Kommazeilen, CHF", revenue_without_comma, 4_298_437.86)
check("Differenz, CHF", round(revenue - revenue_without_comma, 2), 985.52)

# ---------------------------------------------------------------------------
section("Zielarchitektur skizzieren und ADR-Entwürfe")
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

first = [f for f in event_files(include_late=False)]
late_files = [f for f in event_files(include_late=True) if f not in first]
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
