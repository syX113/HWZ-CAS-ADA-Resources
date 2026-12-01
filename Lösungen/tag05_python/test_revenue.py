# Fertige Testdatei zum Kapitel Testing (Folie «pytest: Testdatei, Lauf und Protokoll»).
# Inhalt wie in uebung-2_tests-fuer-den-ki-vorschlag: Funktion, Testdaten, drei Tests.
#
# Vorführung im Terminal, im Ordner des Repositorys:
#   uv run pytest Lösungen/tag05_python/test_revenue.py -q
# Erster Lauf mit dem Vorschlag der KI: die mit «Korrektur» markierte Zeile
# auskommentieren, dann melden zwei Tests einen Fehler (2 failed, 1 passed).
# Zweiter Lauf mit der Zeile: 3 passed.

import pandas as pd


def revenue_per_category(lines, orders, articles):
    """Umsatz je Kategorie ohne stornierte Bestellungen, absteigend sortiert."""
    data = lines[["bestell_id", "artikel_id", "menge", "einzelpreis"]].merge(
        orders[["bestell_id", "status"]], on="bestell_id")
    data = data[data["status"] != "storniert"]
    data = data.merge(articles[["artikel_id", "kategorie"]], on="artikel_id")
    price = data["einzelpreis"].str.replace(",", ".").astype(float)
    data["revenue"] = data["menge"].astype(int) * price
    data["kategorie"] = data["kategorie"].fillna("Unbekannt")      # Korrektur
    result = data.groupby("kategorie", as_index=False)["revenue"].sum()
    return result.sort_values("revenue", ascending=False, ignore_index=True)


def sample_data():
    """Vier Bestellungen, fünf Positionen, drei Artikel."""
    orders = pd.DataFrame({
        "bestell_id": ["B1", "B2", "B3", "B4"],
        "status": ["abgeschlossen", "storniert", None, "versandt"],
    })
    lines = pd.DataFrame({
        "bestell_id": ["B1", "B1", "B2", "B3", "B4"],
        "artikel_id": ["A1", "A2", "A1", "A3", "A2"],
        "menge": ["2", "1", "1", "1", "2"],
        "einzelpreis": ["10.00", "30.00", "10.00", "5,00", "30.00"],
    })
    articles = pd.DataFrame({
        "artikel_id": ["A1", "A2", "A3"],
        "kategorie": ["Hosen", "Jacken", None],
    })
    return lines, orders, articles


def test_total():
    result = revenue_per_category(*sample_data())
    total = round(result["revenue"].sum(), 2)
    assert total == 115.0, f"Summe ist {total}"


def test_one_row_per_category():
    result = revenue_per_category(*sample_data())
    assert len(result) == 3, f"{len(result)} Zeilen: {list(result['kategorie'])}"
    assert result["kategorie"].is_unique, "Kategorie kommt mehrfach vor"


def test_cancelled_not_counted():
    result = revenue_per_category(*sample_data())
    trousers = result.loc[result["kategorie"] == "Hosen", "revenue"].sum()
    assert trousers == 20.0, f"Hosen: {trousers}"
