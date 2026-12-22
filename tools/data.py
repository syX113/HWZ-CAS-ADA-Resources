"""Lesefunktionen für den Datenbestand 2025.

Die Funktionen liefern pandas-DataFrames mit Textspalten. Das Umwandeln in
Zahlen und Datumswerte ist Teil der Übungen und geschieht deshalb hier nicht.
Grosse Dateien liegen gepackt vor (.gz); pandas entpackt sie beim Lesen selbst.
"""
from __future__ import annotations

import gzip
import json
from pathlib import Path

import pandas as pd

from tools import paths


def _open_text(path: Path, encoding: str = "utf-8"):
    """Öffnet eine Textdatei, gepackt oder ungepackt."""
    if path.suffix == ".gz":
        return gzip.open(path, "rt", encoding=encoding)
    return path.open(encoding=encoding)


def read_daily_files(folder: Path, start: str | None = None,
                     end: str | None = None) -> pd.DataFrame:
    """Liest Tagesdateien eines Ordners und überspringt leere Dateien.

    bestellung_2025-02-12.csv umfasst 0 Byte, nicht einmal eine Kopfzeile.
    Ohne die Prüfung bricht pandas mit EmptyDataError ab.
    start und end begrenzen den Zeitraum (Format JJJJ-MM-TT, beide inklusive).
    """
    parts = []
    for path in sorted(folder.glob("*.csv")):
        day = path.stem.rsplit("_", 1)[-1]
        if (start and day < start) or (end and day > end):
            continue
        if path.stat().st_size == 0:
            continue
        parts.append(pd.read_csv(path, sep=";", dtype=str, keep_default_na=False, na_values=[""]))
    if not parts:
        return pd.DataFrame()
    return pd.concat(parts, ignore_index=True)


def read_orders(start: str | None = None, end: str | None = None) -> pd.DataFrame:
    """Bestellungen des Webshops, eine Zeile je Bestellung."""
    return read_daily_files(paths.SHOP_ORDERS, start, end)


def read_order_lines(start: str | None = None, end: str | None = None) -> pd.DataFrame:
    """Bestellpositionen, eine Zeile je Position einer Bestellung."""
    return read_daily_files(paths.SHOP_ORDER_LINES, start, end)


def read_customers(snapshot: str | None = None) -> pd.DataFrame:
    """Kundenstamm aus den drei CRM-Vollabzügen (15.3., 15.7., 15.11.2025).

    Ein Vollabzug enthält alle bis dahin angelegten Kunden. Dieselbe
    Kundennummer in zwei Abzügen ist deshalb keine Dublette. Die Spalte
    abzug nennt das Datum des Abzugs. snapshot wählt einen einzelnen Abzug.
    """
    parts = []
    for path in sorted(paths.CRM.glob("kunde_*.csv*")):
        day = path.name.split("_", 1)[1][:10]
        if snapshot and day != snapshot:
            continue
        table = pd.read_csv(path, sep=";", dtype=str, keep_default_na=False, na_values=[""])
        table["abzug"] = day
        parts.append(table)
    return pd.concat(parts, ignore_index=True)


def read_articles() -> pd.DataFrame:
    """Artikelstamm aus dem PIM."""
    return pd.read_csv(paths.PIM / "artikel.csv", sep=";", dtype=str, keep_default_na=False, na_values=[""])


def read_price_history() -> pd.DataFrame:
    """Preissätze je Artikel mit Gültigkeitsbeginn, ohne Gültigkeitsende."""
    return pd.read_csv(paths.PIM / "preishistorie.csv", sep=";", dtype=str, keep_default_na=False, na_values=[""])


def read_stock(months: list[str] | None = None) -> pd.DataFrame:
    """Tagesbestand je Artikel und Lager (semi-additiv), 12 Monatsdateien.

    months begrenzt auf einzelne Monate, etwa ["2025-01", "2025-02"].
    """
    parts = []
    for path in sorted(paths.STOCK.glob("bestand_*.csv*")):
        month = path.name.split("_", 1)[1][:7]
        if months and month not in months:
            continue
        parts.append(pd.read_csv(path, sep=";", dtype=str))
    return pd.concat(parts, ignore_index=True)


def read_returns() -> pd.DataFrame:
    """Retouren aus dem Retourenportal."""
    return pd.read_csv(paths.RETURNS / "retoure.csv", sep=";", dtype=str, keep_default_na=False, na_values=[""])


def read_legacy_invoices() -> pd.DataFrame:
    """Rechnungszeilen des übernommenen britischen Händlers (Beträge in GBP)."""
    return pd.read_csv(paths.LEGACY / "rechnungszeile.csv.gz", sep=";", dtype=str, keep_default_na=False, na_values=[""])


def read_legacy_item_codes() -> pd.DataFrame:
    """Artikelcodes des Altsystems. Encoding Latin-1, nicht UTF-8."""
    return pd.read_csv(paths.LEGACY / "artikelcode.csv", sep=";", dtype=str, encoding="latin-1")


def read_return_reasons() -> pd.DataFrame:
    """Retourengründe. Encoding Latin-1, nicht UTF-8."""
    return pd.read_csv(paths.REFERENCE / "retourengrund.csv", sep=";", dtype=str, encoding="latin-1")


def read_channels() -> pd.DataFrame:
    """Verkaufskanäle aus zwei Vokabularen."""
    return pd.read_csv(paths.REFERENCE / "kanal.csv", sep=";", dtype=str)


def read_warehouses() -> pd.DataFrame:
    """Die zehn Verteilzentren."""
    return pd.read_csv(paths.REFERENCE / "lager.csv", sep=";", dtype=str)


def event_files(include_late: bool = True) -> list[Path]:
    """Dateien des Event Streams in Lieferreihenfolge.

    Zuerst die 73 Micro-Batches der Erstlieferung, danach die drei
    Nachlieferungen, sofern include_late gesetzt ist.
    """
    files = sorted((paths.WEB / "erstlieferung").glob("events_*.jsonl*"))
    if include_late:
        files += sorted(paths.WEB.glob("nachlieferung_*.jsonl*"))
    return files


def read_event_file(path: Path) -> list[dict]:
    """Liest eine Datei des Event Streams als Liste von Dictionaries."""
    with _open_text(path) as file:
        return [json.loads(line) for line in file if line.strip()]


def read_events(include_late: bool = True) -> pd.DataFrame:
    """Ganzer Event Stream als DataFrame, unsortiert und mit Dubletten.

    Deduplizieren und der Ladeschnitt sind Teil der Übungen und geschehen
    hier nicht. Die Spalte quelldatei nennt die Herkunft jeder Zeile.
    """
    parts = []
    for path in event_files(include_late):
        frame = pd.DataFrame(read_event_file(path))
        frame["quelldatei"] = path.name.removesuffix(".gz")
        parts.append(frame)
    return pd.concat(parts, ignore_index=True)


def read_holidays(country: str = "ch") -> list[dict]:
    """Feiertage 2025 laut Nager.Date, API-Version v3, unverändert (country: "ch" oder "gb")."""
    with (paths.REFERENCE / f"feiertage_{country}_2025.json").open(encoding="utf-8") as file:
        return json.load(file)


def read_exchange_rates() -> dict:
    """Wechselkurse GBP/CHF 2025, unveränderte Antwort des Frankfurter-Dienstes.

    An Wochenenden und Feiertagen fehlt ein Kurs; der letzte bekannte gilt weiter.
    """
    with (paths.REFERENCE / "wechselkurs_gbp_2025.json").open(encoding="utf-8") as file:
        return json.load(file)


def to_number(column: pd.Series) -> pd.Series:
    """Wandelt eine Preisspalte in Zahlen um, Dezimalkomma eingeschlossen."""
    return column.str.replace(",", ".", regex=False).astype(float)
