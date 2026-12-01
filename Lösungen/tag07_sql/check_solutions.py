"""Prüft alle Lösungen von Tag 7 gegen ihre Kontrollwerte.

Das Skript lädt bei Bedarf die lokale DuckDB-Kopie neu, führt jede
Lösungsdatei aus und vergleicht die Ergebnisse mit den Werten, die in den
Lösungen genannt sind. Danach führt es die Aufgabendateien aus und prüft,
dass nur die beabsichtigten Stellen scheitern (Lücken ??? und die Fassungen,
die absichtlich nicht laufen).

Aufruf aus dem Hauptordner des Repositorys:

    .venv/bin/python Lösungen/tag07_sql/check_solutions.py            # vorhandene Datenbank
    .venv/bin/python Lösungen/tag07_sql/check_solutions.py --reload   # vorher neu laden
"""
from __future__ import annotations

import argparse
import io
import sys
from contextlib import redirect_stdout
from decimal import Decimal
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT))
sys.path.insert(0, str(ROOT / "tag07_sql"))

import local_duckdb as local  # noqa: E402
from tools.checks import check, finish  # noqa: E402

SOLUTIONS = Path(__file__).resolve().parent
TASKS = ROOT / "tag07_sql"


def results_of(con, path: Path) -> list[tuple[list[str], list[tuple]]]:
    """Führt eine Datei aus und liefert die Ergebnisse aller Abfragen mit Daten."""
    collected = []
    for _, statement in local.split_statements(path.read_text(encoding="utf-8")):
        result = local.execute(con, statement)
        if result and result[0] and not local._is_status(result[0]):
            collected.append(result)
    return collected


def cell(results, number: int, column: str, row: int = 0):
    """Wert einer Spalte im Ergebnis Nummer number (ab 1)."""
    columns, rows = results[number - 1]
    value = rows[row][[c.lower() for c in columns].index(column)]
    return float(value) if isinstance(value, float) else value


def rows_as_dict(results, number: int, key: str, column: str) -> dict:
    columns, rows = results[number - 1]
    names = [c.lower() for c in columns]
    return {row[names.index(key)]: row[names.index(column)] for row in rows}


def count_errors(con, path: Path) -> int:
    with redirect_stdout(io.StringIO()):
        return local.run_file(con, path, echo=False)


def main() -> None:
    parser = argparse.ArgumentParser(description="Kontrollwerte Tag 7 prüfen")
    parser.add_argument("--db-dir", type=Path, default=local.DEFAULT_DB_DIR)
    parser.add_argument("--reload", action="store_true", help="Rohdaten und Vorbereitung neu laden")
    args = parser.parse_args()
    if args.reload:
        local.load(args.db_dir)
    con = local.connect(args.db_dir)

    print("\nVorbereitung")
    core = results_of(con, TASKS / "vorbereitung-1_kernschicht.sql")
    counts = rows_as_dict(core, 1, "table_name", "row_count")
    for table, expected in [("BESTELLUNG", 58110), ("BESTELLPOSITION", 84310),
                            ("KUNDE_ABZUG", 262764), ("KUNDE", 94043),
                            ("ARTIKEL", 29120), ("PREISHISTORIE", 49429)]:
        check(f"ARBEIT.CORE.{table}", counts[table], expected)
    dims = results_of(con, TASKS / "vorbereitung-2_dimensionen.sql")
    rows = rows_as_dict(dims, 1, "table_name", "row_count")
    current = rows_as_dict(dims, 1, "table_name", "current_count")
    check("DIM_DATUM Zeilen", rows["DIM_DATUM"], 365)
    check("DIM_KUNDE Sätze", rows["DIM_KUNDE"], 116683)
    check("DIM_KUNDE aktuell", current["DIM_KUNDE"], 94044)
    check("DIM_ARTIKEL Sätze", rows["DIM_ARTIKEL"], 49430)
    check("DIM_ARTIKEL aktuell", current["DIM_ARTIKEL"], 29121)
    weekend = con.execute("SELECT COUNT(*) FROM ARBEIT.MART.DIM_DATUM WHERE ist_wochenende").fetchone()[0]
    check("DIM_DATUM Wochenendtage", weekend, 104)
    holidays = con.execute("SELECT COUNT(*) FROM ARBEIT.MART.DIM_DATUM WHERE ist_feiertag_ch").fetchone()[0]
    check("DIM_DATUM Feiertage CH landesweit", holidays, 4)
    nan_rows = con.execute("SELECT COUNT(*) FROM ARBEIT.CORE.KUNDE_ABZUG "
                           "WHERE ort = 'nan' OR land IN ('Deutschland', 'España')").fetchone()[0]
    check("KUNDE_ABZUG ohne 'nan' und ohne Landesvarianten", nan_rows, 0)
    no_place = con.execute("SELECT COUNT(*) FROM ARBEIT.MART.DIM_KUNDE "
                           "WHERE ist_aktuell AND kunde_sid > 0 AND ort IS NULL").fetchone()[0]
    check("DIM_KUNDE aktuell ohne Ort (wie Tag 8)", no_place, 902)

    print("\nuebung-1_wie-viele-kunden")
    r = results_of(con, SOLUTIONS / "uebung-1_wie-viele-kunden_loesung.sql")
    check("Zeilen CRM.RAW.KUNDE", cell(r, 1, "row_count"), 262878)
    check("Abzüge", cell(r, 1, "snapshot_count"), 3)
    check("Kunden", cell(r, 1, "customer_count"), 94043)
    check("Abzug und Kunde", cell(r, 1, "snapshot_customer_count"), 262764)
    check("Dubletten je Abzug", [row[3] for row in r[1][1]], [37, 38, 39])
    check("Zeilen letzter Abzug", cell(r, 2, "row_count", 2), 94082)
    check("Dublettenzeilen", cell(r, 3, "duplicate_rows"), 114)
    check("Kunden mit Dubletten", cell(r, 3, "customer_count"), 39)
    check("nach Entfernen der Dubletten", cell(r, 4, "row_count"), 262764)
    check("ARBEIT.CORE.KUNDE", cell(r, 5, "customer_count"), 94043)

    print("\nuebung-1_ohne-stornierungen")
    r = results_of(con, SOLUTIONS / "uebung-1_ohne-stornierungen_loesung.sql")
    check("alle Bestellungen", cell(r, 1, "all_orders"), 58110)
    check("mit Status", cell(r, 1, "with_status"), 58085)
    check("status <> 'storniert'", cell(r, 1, "not_equal"), 49428)
    check("NOT (status = 'storniert')", cell(r, 1, "negated_equal"), 49428)
    check("IS DISTINCT FROM", cell(r, 1, "distinct_from"), 49453)
    check("Umsatz mit <>", cell(r, 2, "revenue_not_equal"), Decimal("4297460.03"))
    check("Umsatz mit IS DISTINCT FROM", cell(r, 2, "revenue_distinct_from"), Decimal("4299423.38"))
    check("Umsatz ohne Status", cell(r, 2, "revenue_without_status"), Decimal("1963.35"))
    check("Positionsstatus der 25", rows_as_dict(r, 3, "line_status", "order_count"),
          {"abgeschlossen": 8, "offen": 7, "retourniert": 5, "versandt": 4, "storniert": 1})
    check("Positionen der 25", sum(row[2] for row in r[2][1]), 31)
    check("stornierte Position", cell(r, 4, "bestell_id"), "B0121257")

    print("\nuebung-1_bestellte-artikel")
    r = results_of(con, SOLUTIONS / "uebung-1_bestellte-artikel_loesung.sql")
    check("Zeilenbilanz", [row[1] for row in r[0][1]], [84169, 84177, 84310, 84318])
    check("Summe vor Verbund", cell(r, 2, "sum_before_join"), 84186)
    check("Summe nach Verbund", cell(r, 2, "sum_after_join"), 159446)
    check("anzahl_artikel mal Positionen", cell(r, 3, "sum_times_lines"), 159446)
    check("Positionen ohne Bestellung", rows_as_dict(r, 4, "origin", "line_count"),
          {"12.2.2025": 124, "andere Tage": 17})
    check("Positionen je Umfang", [(row[1], row[2]) for row in r[4][1]],
          [(84310, 84304), (84169, 84163), (71633, 71627)])

    print("\nuebung-1_reihenfolge-der-auswertung")
    r = results_of(con, SOLUTIONS / "uebung-1_reihenfolge-der-auswertung_loesung.sql")
    check("Fassung 1, Dezember", cell(r, 1, "revenue"), Decimal("599351.83"))
    check("Fassung 3", rows_as_dict(r, 2, "kategorie", "revenue"),
          {"Outerwear & Coats": Decimal("73856.10"), "Jeans": Decimal("69319.95"),
           "Sweaters": Decimal("50991.66")})
    check("Top 3 je Monat, Zeilen", len(r[2][1]), 36)
    check("Gegenprobe ohne QUALIFY", cell(r, 4, "row_count"), 36)

    print("\nuebung-2_generiertes-sql-pruefen")
    r = results_of(con, SOLUTIONS / "uebung-2_generiertes-sql-pruefen_loesung.sql")
    generated = {k: round(float(v), 2) for k, v in rows_as_dict(r, 1, "segment", "avg_order_value").items()}
    check("Assistent", generated, {"geschaeft": 108.53, "grosskunde": 270.27, "neu": 60.3, "privat": 51.09})
    check("Zeilen nach Verbund", cell(r, 2, "row_count"), 183783)
    check("Bestellungen nach Verbund", cell(r, 2, "order_count"), 48125)
    check("ohne Status", cell(r, 4, "without_status"), 25)
    check("ohne Stammsatz", cell(r, 4, "without_master"), 1495)
    check("ohne Stammsatz, nicht storniert", cell(r, 4, "without_master_not_cancelled"), 1296)
    corrected = {k: round(float(v), 2) for k, v in rows_as_dict(r, 5, "customer_segment", "avg_order_value").items()}
    check("korrigiert", corrected, {"geschaeft": 211.3, "grosskunde": 629.96, "neu": 85.8,
                                    "ohne Stammsatz": 90.15, "privat": 68.7})
    check("Bestellungen privat", rows_as_dict(r, 5, "customer_segment", "order_count")["privat"], 36858)
    check("Gegenprobe Bestellwert", round(float(cell(r, 6, "avg_order_value")), 2), 86.95)

    print("\nuebung-2_nie-oder-nicht")
    r = results_of(con, SOLUTIONS / "uebung-2_nie-oder-nicht_loesung.sql")
    check("Fassung A", cell(r, 1, "customer_count"), 38834)
    check("Fassung B", cell(r, 2, "customer_count"), 35739)
    check("Mengenvergleich", rows_as_dict(r, 3, "side", "customer_count"), {"nur in A": 3108, "nur in B": 13})
    check("Kunden mit Bestellung", cell(r, 4, "customers_with_orders"), 44020)
    check("Kunden mit Stornierung", cell(r, 4, "customers_with_cancellation"), 8281)
    check("Retouren", cell(r, 5, "return_count"), 8581)
    check("Retouren mit Kunde", cell(r, 5, "with_customer"), 8579)
    check("ohne Retoure, NOT EXISTS", cell(r, 6, "customer_count"), 38321)
    check("mit Retoure", cell(r, 7, "customers_with_return"), 5699)
    not_in = con.execute("SELECT COUNT(DISTINCT b.kunde_id) FROM SHOP.RAW.BESTELLUNG b "
                         "WHERE b.kunde_id NOT IN (SELECT r.kunde_id FROM RETOURE.RAW.RETOURE r)").fetchone()[0]
    check("Fassung C mit NOT IN", not_in, 0)

    print("\nuebung-3_grain-der-fact-table")
    r = results_of(con, SOLUTIONS / "uebung-3_grain-der-fact-table_loesung.sql")
    check("Positionen", cell(r, 1, "line_count"), 71633)
    check("Tag, Kunde, Artikel", cell(r, 1, "day_customer_article_count"), 71632)
    check("Doppelte Kombination", [(row[3], row[4]) for row in r[1][1]], [("B0011820", 1), ("B0011820", 2)])
    check("Kunden-Tage mit mehreren Bestellungen", cell(r, 3, "customer_days_with_several_orders"), 68)
    check("Bestellungen", cell(r, 4, "order_count"), 49446)
    check("abweichender Status", sum(row[2] for row in r[4][1]), 31)

    print("\nuebung-3_lagerbestand")
    r = results_of(con, SOLUTIONS / "uebung-3_lagerbestand_loesung.sql")
    check("Zeilen", cell(r, 1, "row_count"), 1782501)
    check("Grain", cell(r, 1, "day_article_warehouse_count"), 1782501)
    check("Tage", cell(r, 1, "day_count"), 357)
    check("Artikel", cell(r, 1, "article_count"), 4993)
    check("Kachelzahl", cell(r, 2, "tile_value"), 24827111)
    check("je Tag", round(float(cell(r, 2, "tile_value_per_day")), 2), 69543.73)
    check("31.12.2025", cell(r, 3, "stock_year_end"), 79024)
    check("Durchschnitt", round(float(cell(r, 3, "avg_daily_stock")), 2), 69543.73)
    check("Quartalsenden", [row[1] for row in r[3][1]], [64080, 69261, 74839, 79024])
    check("fehlende Tage", [str(row[0]) for row in r[4][1]],
          ["2025-02-03", "2025-02-04", "2025-03-17", "2025-04-06",
           "2025-07-20", "2025-09-09", "2025-11-24", "2025-12-08"])

    print("\nuebung-4_dim-kunde-nachvollziehen")
    r = results_of(con, SOLUTIONS / "uebung-4_dim-kunde-nachvollziehen_loesung.sql")
    check("neue Kunden 15.7.", cell(r, 1, "new_customers"), 6331)
    check("Segmentwechsel 15.7.", cell(r, 2, "changed_segment"), 10665)
    check("abgeschlossen je Stichtag", [row[1] for row in r[2][1]], [10665, 11974])
    check("Sätze", cell(r, 4, "row_count"), 116683)
    check("aktuell", cell(r, 4, "current_count"), 94044)
    check("abgeschlossen", cell(r, 4, "closed_count"), 22639)
    check("K000325", [row[2] for row in r[4][1]], ["neu", "privat", "geschaeft"])
    check("K000325 erste Version ab", str(cell(r, 5, "gueltig_ab")), "2024-08-31")
    for number in (6, 7, 8, 9):
        check(f"Zusicherung {number - 5} DIM_KUNDE", cell(r, number, "violations"), 0)
    check("Zusicherungen DIM_ARTIKEL", list(r[9][1][0]), [0, 0, 0, 0])
    check("ort als Type 2", rows_as_dict(r, 11, "change_type", "extra_versions"),
          {"nachher ohne Ort": 115, "vorher ohne Ort": 120})

    print("\nuebung-4_fact-table-laden")
    r = results_of(con, SOLUTIONS / "uebung-4_fact-table-laden_loesung.sql")
    check("Zeilen", cell(r, 1, "row_count"), 71633)
    check("Umsatz", cell(r, 1, "revenue"), Decimal("4299423.38"))
    check("Bestellungen", cell(r, 1, "order_count"), 49446)
    check("kunde_sid = -1", cell(r, 1, "unknown_customer_rows"), 1902)
    check("artikel_sid = -1", cell(r, 1, "unknown_article_rows"), 0)
    check("Herkunft -1", rows_as_dict(r, 2, "period", "row_count"),
          {"ab 15.11.2025": 1865, "vor 15.11.2025": 37})
    check("Quelle", cell(r, 3, "source_amount"), Decimal("5049041.41"))
    check("storniert", cell(r, 3, "cancelled_amount"), Decimal("740262.21"))
    check("ohne Bestellkopf", cell(r, 3, "without_order_amount"), Decimal("9355.82"))
    check("Ziel", cell(r, 3, "target_amount"), Decimal("4299423.38"))
    check("unerklärt", cell(r, 3, "unexplained_difference"), Decimal("0.00"))
    check("Gegenprobe je Monat", list(r[3][1][0]), [0, 0])

    print("\nuebung-4_wechseltag")
    r = results_of(con, SOLUTIONS / "uebung-4_wechseltag_loesung.sql")
    check("Zeilen mit BETWEEN", cell(r, 1, "row_count"), 71845)
    check("Positionen", cell(r, 1, "line_count"), 71633)
    check("Umsatz mit BETWEEN", cell(r, 1, "revenue"), Decimal("4313226.69"))
    check("doppelt über Kunde", cell(r, 2, "lines_customer"), 77)
    check("doppelt über Artikel", cell(r, 2, "lines_article"), 135)
    check("doppelt über beide", cell(r, 2, "lines_both"), 0)
    check("zusätzliche Zeilen", cell(r, 2, "extra_rows"), 212)
    check("zusätzlicher Umsatz", cell(r, 2, "extra_revenue"), Decimal("13803.31"))
    check("Wechseltage Kunde", {str(k): v for k, v in rows_as_dict(r, 3, "bestelltag", "order_count").items()},
          {"2025-07-15": 23, "2025-11-15": 31})
    check("korrigiert, Zeilen", cell(r, 4, "row_count"), 71633)
    check("korrigiert, Umsatz", cell(r, 4, "revenue"), Decimal("4299423.38"))

    print("\nuebung-5_zwei-fassungen")
    r = results_of(con, SOLUTIONS / "uebung-5_zwei-fassungen_loesung.sql")
    check("Fassung A, Zeilen", len(r[0][1]), 27)
    check("Fassung B, Zeilen", len(r[1][1]), 27)
    check("Fassung A, Summe", sum(row[1] for row in r[0][1]), Decimal("277673.41"))
    check("Fassung B, oberste Kategorie", (r[1][1][0][0], r[1][1][0][1]),
          ("Outerwear & Coats", Decimal("35842.36")))
    check("Gegenprobe IS NOT DISTINCT FROM", list(r[2][1][0]), [27, 27, 0, 0])
    check("Gegenprobe mit =", list(r[3][1][0]), [1, 1])
    check("Faktenzeilen März", cell(r, 5, "fact_rows"), 4610)
    check("Umsatz März", cell(r, 5, "revenue"), Decimal("277673.41"))
    check("ohne Kategorie", cell(r, 5, "revenue_without_category"), Decimal("276.55"))
    check("kunde_sid ohne Dimensionszeile", cell(r, 6, "fact_rows_without_customer_row"), 0)

    print("\nAufgabendateien: nur beabsichtigte Fehler")
    expected_errors = {
        "uebung-1_wie-viele-kunden.sql": 1,
        "uebung-1_ohne-stornierungen.sql": 0,
        "uebung-1_bestellte-artikel.sql": 0,
        "uebung-1_reihenfolge-der-auswertung.sql": 2,
        "uebung-2_generiertes-sql-pruefen.sql": 1,
        "uebung-2_nie-oder-nicht.sql": 0,
        "uebung-3_grain-der-fact-table.sql": 0,
        "uebung-3_lagerbestand.sql": 1,
        "uebung-4_dim-kunde-nachvollziehen.sql": 0,
        "uebung-4_fact-table-laden.sql": 2,
        "uebung-4_wechseltag.sql": 1,
        "uebung-5_zwei-fassungen.sql": 1,
    }
    for name, expected in expected_errors.items():
        check(f"Fehler in {name}", count_errors(con, TASKS / name), expected)
    # Die Aufgabendatei ersetzt FAKT_BESTELLUNG nicht; zur Sicherheit neu laden
    with redirect_stdout(io.StringIO()):
        results_of(con, SOLUTIONS / "uebung-4_fact-table-laden_loesung.sql")
    con.execute("CHECKPOINT ARBEIT")
    finish()


if __name__ == "__main__":
    main()
