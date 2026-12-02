"""Leitet den kleinen Auszug für Übung 1 aus dem Datenbestand 2025 ab.

Gelesen werden die Tagesdateien unter daten/shop/. Behalten werden alle
Bestellungen von zwölf ausgewählten Kunden und deren Positionen. Die Zeilen
werden unverändert übernommen (gleiche Spalten, gleiche Schreibweise, gleiche
Reihenfolge wie in den Tagesdateien). Aufruf aus dem Repository:

    uv run python tag05_python/daten/make_extract.py
"""
from __future__ import annotations

import csv
from pathlib import Path

from tools import paths

# Ausgewählte Kunden und der Grund für die Auswahl
CUSTOMERS = {
    "K017600": "vier Bestellungen mit vier verschiedenen Status",
    "K054190": "Position mit Dezimalkomma (180,00)",
    "K016757": "Bestellung ohne Status in der Bestelldatei",
    "K041959": "vier Bestellungen, darunter storniert und retourniert",
    "K014068": "vier Bestellungen, darunter storniert und retourniert",
    "K000952": "drei Bestellungen, gemischte Status",
    "K001916": "drei Bestellungen, eine davon storniert",
    "K001967": "drei Bestellungen, keine storniert",
    "K000613": "zwei Bestellungen, eine retourniert",
    "K000244": "zwei Bestellungen, beide storniert",
    "K013705": "eine Bestellung, storniert",
    "K005537": "eine Bestellung, versandt",
}

TARGET = Path(__file__).resolve().parent


def copy_rows(folder: Path, target: Path, keep) -> int:
    """Schreibt Kopfzeile und alle Zeilen, für die keep(felder) wahr ist."""
    header = None
    kept = 0
    with target.open("w", encoding="utf-8", newline="") as out:
        for path in sorted(folder.glob("*.csv")):
            with path.open(encoding="utf-8", newline="") as file:
                text_lines = file.read().splitlines()
            if not text_lines:              # leere Tagesdatei (2025-02-12)
                continue
            if header is None:
                header = text_lines[0]
                out.write(header + "\n")
            for fields, raw in zip(csv.reader(text_lines[1:], delimiter=";"), text_lines[1:]):
                if keep(fields):
                    out.write(raw + "\n")
                    kept += 1
    return kept


def main() -> None:
    order_ids: set[str] = set()

    def keep_order(fields: list[str]) -> bool:
        # Spalte 2 ist kunde_id, Spalte 1 bestell_id
        if fields[1] in CUSTOMERS:
            order_ids.add(fields[0])
            return True
        return False

    n_orders = copy_rows(paths.SHOP_ORDERS, TARGET / "bestellung_klein.csv", keep_order)
    n_lines = copy_rows(paths.SHOP_ORDER_LINES, TARGET / "bestellposition_klein.csv",
                        lambda fields: fields[0] in order_ids)
    print(f"{len(CUSTOMERS)} Kunden, {n_orders} Bestellungen, {n_lines} Positionen")


if __name__ == "__main__":
    main()
