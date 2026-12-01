"""Rechnet alle Zahlen der Aufgaben und Lösungen von Tag 4 nach.

Aufruf im Repository-Ordner:
    .venv/bin/python "Lösungen/tag04_architektur_governance/check_figures.py"
Laufzeit rund eine Minute (Web-Ereignisse und Altsystem sind gross).
"""
from __future__ import annotations

import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2]))

import pandas as pd  # noqa: E402

from tools import paths  # noqa: E402
from tools.checks import check, finish  # noqa: E402
from tools.data import (read_articles, read_customers, read_events,  # noqa: E402
                        read_legacy_invoices, read_order_lines, read_orders,
                        read_price_history, read_stock, to_number)

SNAPSHOTS = ["2025-03-15", "2025-07-15", "2025-11-15"]
CUTOFF = pd.Timestamp("2026-01-01T00:00:00Z")


def section(title: str) -> None:
    print(f"\n== {title} ==")


# ---------------------------------------------------------------- Grundlagen
orders = read_orders()
lines = read_order_lines()
lines["price"] = to_number(lines["einzelpreis"])
lines["qty"] = pd.to_numeric(lines["menge"])
lines["revenue"] = lines["qty"] * lines["price"]
orders["day"] = pd.to_datetime(orders["bestelldatum"]).dt.normalize()
order_lines = lines.drop(columns=["status"]).merge(
    orders[["bestell_id", "status", "day"]], on="bestell_id", how="inner")
valid = order_lines[order_lines["status"].ne("storniert")]   # ohne Status zählt mit

customers = {s: read_customers(s) for s in SNAPSHOTS}
all_customers = pd.concat(customers.values(), ignore_index=True)
crm_ids = set(all_customers["kunde_id"])
latest = (all_customers.drop_duplicates(["kunde_id", "abzug"])
          .sort_values("abzug").groupby("kunde_id").tail(1))

# ------------------------------------------------- Kardinalitäten prüfen
section("Kardinalitäten prüfen")
check("Bestellungen", len(orders), 58110)
missing = orders[~orders["kunde_id"].isin(crm_ids)].copy()
missing["k9"] = missing["kunde_id"].str.startswith("K9")
check("Bestellungen ohne Kundenstammsatz", len(missing), 1495)
check("davon Nummern ab K9", int(missing["k9"].sum()), 30)
other = missing[~missing["k9"]]
check("davon übrige", len(other), 1465)
check("übrige: verschiedene Kunden", other["kunde_id"].nunique(), 1134)
check("übrige: erster Tag", str(other["day"].min().date()), "2025-11-17")
check("übrige: letzter Tag", str(other["day"].max().date()), "2025-12-31")
check("übrige: Nummern im Bereich des CRM", bool(other["kunde_id"].max() <= max(crm_ids)), True)
check("Nummernkreis CRM", f"{min(crm_ids)} bis {max(crm_ids)}", "K000001 bis K100000")
k9_days = missing[missing["k9"]]["day"]
check("K9 bis 15.11.", int((k9_days <= "2025-11-15").sum()), 24)
month = orders["day"].dt.month
miss_month = missing["day"].dt.month
check("Bestellungen Jan bis Okt", int((month <= 10).sum()), 43260)
check("ohne Stammsatz Jan bis Okt", int((miss_month <= 10).sum()), 23)
check("Bestellungen Nov", int((month == 11).sum()), 6820)
check("ohne Stammsatz Nov", int((miss_month == 11).sum()), 147)
check("Bestellungen Dez", int((month == 12).sum()), 8030)
check("ohne Stammsatz Dez", int((miss_month == 12).sum()), 1325)
check("Anteil Dez in %", round(1325 / 8030 * 100, 2), 16.50)

articles = read_articles()
no_cat = articles[articles["kategorie"].isna()]
check("Artikel", len(articles), 29120)
check("Artikel ohne Kategorie", len(no_cat), 60)
check("davon Women", int((no_cat["abteilung"] == "Women").sum()), 37)
check("davon Men", int((no_cat["abteilung"] == "Men").sum()), 23)
nc_valid = valid[valid["artikel_id"].isin(no_cat["artikel_id"])]
check("gültige Positionen ohne Kategorie", len(nc_valid), 126)
check("Umsatz ohne Kategorie", round(nc_valid["revenue"].sum(), 2), 8376.48)

stock = read_stock()
check("Bestandszeilen", len(stock), 1782501)
check("Artikel mit Bestand", stock["artikel_id"].nunique(), 4993)
check("Tage mit Daten", stock["datum"].nunique(), 357)
days_per_article = stock.groupby("artikel_id")["datum"].nunique()
check("jeder Artikel an allen 357 Tagen", bool((days_per_article == 357).all()), True)
check("Zeilen mit Bestand 0", int((pd.to_numeric(stock["bestand"]) == 0).sum()), 0)
check("Artikel ohne Bestandszeile", len(articles) - stock["artikel_id"].nunique(), 24127)

prices = read_price_history()
per_article = prices.groupby("artikel_id").size().value_counts().sort_index()
check("Preisstände", len(prices), 49429)
check("Artikel mit 1/2/3 Preisständen", per_article.tolist(), [13106, 11719, 4295])
check("Preisstände je Artikel im Mittel", round(len(prices) / len(articles), 2), 1.70)
check("gültige Positionen", len(valid), 71633)
check("Umsatz ohne Stornierungen", round(valid["revenue"].sum(), 2), 4299423.38)
fan = valid.merge(prices, on="artikel_id", how="inner")
check("Zeilen nach Join nur über artikel_id", len(fan), 121521)
check("Umsatz nach Join nur über artikel_id", round(fan["revenue"].sum(), 2), 7348742.74)

# ------------------------------------------------------ Schlüssel prüfen
section("Schlüssel prüfen")
c11 = customers["2025-11-15"]
check("CRM 15.11.: Zeilen", len(c11), 94082)
check("CRM 15.11.: verschiedene kunde_id", c11["kunde_id"].nunique(), 94043)
dup11 = c11[c11.duplicated("kunde_id", keep=False)]
check("CRM 15.11.: doppelte Nummern", dup11["kunde_id"].nunique(), 39)
same_but_case = dup11.drop(columns=["name"]).assign(n=dup11["name"].str.upper())
check("Dubletten gleich bis auf Grossschreibung", int(same_but_case.duplicated(keep=False).sum()), 78)
check("Beispiel K000151", sorted(c11[c11["kunde_id"] == "K000151"]["name"]), ["KIMBERLY THOMAS", "Kimberly Thomas"])
check("Dubletten je Abzug", [int(customers[s].duplicated("kunde_id").sum()) for s in SNAPSHOTS], [37, 38, 39])

legacy = read_legacy_invoices()
check("Altsystem: Zeilen", len(legacy), 516384)
pairs = legacy.groupby(["Invoice", "StockCode"]).size()
check("Altsystem: verschiedene (Invoice, StockCode)", len(pairs), 506358)
check("Altsystem: Kombinationen mehrfach", int((pairs > 1).sum()), 9105)
check("Altsystem: vollständige Kopien", int(legacy.duplicated().sum()), 4989)
dedup = legacy.drop_duplicates()
check("mehrfach auch ohne Kopien", int((dedup.groupby(["Invoice", "StockCode"]).size() > 1).sum()), 4842)
ex = legacy[(legacy["Invoice"] == "536381") & (legacy["StockCode"] == "71270")]
check("Beispiel 536381/71270 Mengen", sorted(ex["Quantity"].astype(int).tolist()), [1, 3])

check("Lager: verschiedene Tripel", len(stock.drop_duplicates(["artikel_id", "lager_id", "datum"])), 1782501)
check("Lager: verschiedene (artikel_id, datum)", len(stock.drop_duplicates(["artikel_id", "datum"])), 1782501)
check("Lager: Kombinationen Artikel und Lager", len(stock.drop_duplicates(["artikel_id", "lager_id"])), 4993)
article_warehouse = articles.set_index("artikel_id")["lager_id"]
stock_warehouse = stock.drop_duplicates("artikel_id").set_index("artikel_id")["lager_id"]
check("Lager wie im Artikelstamm", bool((stock_warehouse == article_warehouse.loc[stock_warehouse.index]).all()), True)

events_raw = read_events(include_late=True)
check("Ereignisse roh", len(events_raw), 830157)
check("verschiedene event_id", events_raw["event_id"].nunique(), 828657)
dup_ev = events_raw[events_raw.duplicated("event_id", keep=False)]
check("event_id doppelt", dup_ev["event_id"].nunique(), 1500)
content = [c for c in events_raw.columns if c != "quelldatei"]
check("Kopien inhaltsgleich", len(dup_ev.drop_duplicates(content)), 1500)
late = dup_ev.groupby("event_id")["quelldatei"].apply(lambda s: s.str.startswith("nachlieferung").sum())
check("je Kopie genau einmal in einer Nachlieferung", bool((late == 1).all()), True)

# ---------------------------------------------------- Sitzung definieren
section("Sitzung definieren")
ev = events_raw.drop_duplicates("event_id").copy()
ev["ts"] = pd.to_datetime(ev["zeitpunkt_utc"], utc=True)
ev = ev[ev["ts"] < CUTOFF].sort_values(["besucher_id", "ts", "event_id"])
check("Ereignisse im Geschäftsjahr", len(ev), 828407)
gap = ev.groupby("besucher_id")["ts"].diff()
ev["rule_session"] = (gap.isna() | (gap > pd.Timedelta("30min"))).cumsum()
check("Sitzungen nach 30-Minuten-Regel", int(ev["rule_session"].nunique()), 206089)
check("Sitzungen laut sitzung_id", ev["sitzung_id"].nunique(), 184061)
split = ev.groupby("sitzung_id")["rule_session"].nunique()
check("sitzung_id, die die Regel teilt", int((split > 1).sum()), 34409)
check("davon in genau zwei Teile", int(split.max()), 2)
ev2 = ev.sort_values(["sitzung_id", "ts", "event_id"])
gap_in_session = ev2.groupby("sitzung_id")["ts"].diff()
after_gap = ev2[gap_in_session > pd.Timedelta("30min")]
check("Ereignis nach der Lücke ist immer kasse", after_gap["typ"].unique().tolist(), ["kasse"])
hours = gap_in_session[gap_in_session > pd.Timedelta("30min")].dt.total_seconds() / 3600
check("Lücke mindestens 24 Stunden", bool(hours.min() >= 24), True)
check("Lücke höchstens 97 Stunden", bool(hours.max() < 97), True)
multi = ev.groupby("rule_session").agg(ids=("sitzung_id", "nunique"), channels=("kanal", "nunique"))
check("Regel-Sitzungen mit mehreren sitzung_id", int((multi["ids"] > 1).sum()), 10141)
check("zusätzliche sitzung_id darin", int((multi["ids"] - 1).sum()), 12381)
check("darunter mit Kanalwechsel", int(((multi["ids"] > 1) & (multi["channels"] > 1)).sum()), 7351)
check("Brücke 184'061 + 34'409 - 12'381", 184061 + 34409 - 12381, 206089)
ex1 = ev[ev["sitzung_id"] == "S0005d109af"]
check("Beispiel V51b9cd1f: Ereignisse", len(ex1), 7)
check("Beispiel V51b9cd1f: Regel-Sitzungen", int(ex1["rule_session"].nunique()), 2)
ex2 = ev[(ev["besucher_id"] == "V0015f087")
         & ev["ts"].between(pd.Timestamp("2025-05-23T05:30:00Z"), pd.Timestamp("2025-05-23T06:15:00Z"))]
check("Beispiel V0015f087: Ereignisse", len(ex2), 25)
check("Beispiel V0015f087: sitzung_id", ex2["sitzung_id"].nunique(), 2)
check("Beispiel V0015f087: Regel-Sitzungen", int(ex2["rule_session"].nunique()), 1)
check("Beispiel V0015f087: Kanäle", sorted(ex2["kanal"].unique()), ["Adwords", "Facebook"])
check("Besucher", ev["besucher_id"].nunique(), 143698)
search = int((orders["kanal"] == "Search").sum())
check("Bestellungen Search", search, 40947)
check("Anteil Search in %", round(search / len(orders) * 100, 1), 70.5)
check("Differenz der Sitzungszahlen", 206089 - 184061, 22028)

# ------------------------------------------------------- Golden Record
section("Golden Record")
k1 = all_customers[all_customers["kunde_id"] == "K035469"]
check("K035469: Zeilen", len(k1), 6)
check("K035469: Segmente je Abzug", k1.drop_duplicates("abzug")["segment"].tolist(), ["neu", "neu", "privat"])
k2 = all_customers[all_customers["kunde_id"] == "K009622"]
check("K009622: Ort je Abzug", k2["ort"].fillna("").tolist(), ["Itingá do Pará", "Itingá do Pará", ""])
check("K009622: PLZ unverändert", k2["plz"].nunique(), 1)
places = all_customers.drop_duplicates(["kunde_id", "abzug"]).pivot_table(
    index="kunde_id", columns="abzug", values="ort", aggfunc="first")
lost = places[places["2025-07-15"].notna() & places["2025-11-15"].isna()]
check("Ort am 15.7. vorhanden, am 15.11. leer", len(lost), 77)
email_size = latest.groupby("email")["kunde_id"].transform("size")
check("Kunden ohne Dubletten", len(latest), 94043)
check("Kunden mit geteilter E-Mail-Adresse", int((email_size > 1).sum()), 24027)
check("Anteil in %", round((email_size > 1).mean() * 100, 1), 25.5)
check("verschiedene E-Mail-Adressen", latest["email"].nunique(), 79600)
check("höchstens Kunden je Adresse", int(email_size.max()), 20)
four = latest.groupby(["name", "email", "alter", "geschlecht"])["kunde_id"].transform("size")
check("gleich in Name, E-Mail, Alter, Geschlecht", int((four > 1).sum()), 797)
aaron_brown = latest[latest["email"] == "aaronbrown@example.com"]
check("aaronbrown@example.com", sorted(aaron_brown["kunde_id"]), ["K054655", "K099718"])
check("Länder der beiden", sorted(aaron_brown["land"]), ["China", "United States"])

# ------------------------------------------------------ Vorfälle zuordnen
section("Vorfälle zuordnen")
check("Umsatz gesamt", round(order_lines["revenue"].sum(), 2), 5039685.59)
check("Bestellungen ohne Status", int(orders["status"].isna().sum()), 25)
no_status = order_lines[order_lines["status"].isna()]["revenue"].sum()
check("Umsatz der Bestellungen ohne Status", round(no_status, 2), 1963.35)
check("Filter, der fehlenden Status verwirft", round(valid["revenue"].sum() - no_status, 2), 4297460.03)
crm_countries = latest["land"].value_counts()
check("Länderbezeichnungen im CRM", len(crm_countries), 16)
check("Germany / Deutschland", [int(crm_countries["Germany"]), int(crm_countries["Deutschland"])], [3905, 2])
check("Spain / España", [int(crm_countries["Spain"]), int(crm_countries["España"])], [3820, 2])
check("Länderbezeichnungen im Altsystem", legacy["Country"].nunique(), 38)
raw = (paths.REFERENCE / "retourengrund.csv").read_bytes()
check("Retourengrund enthält Latin-1-Bytes", b"Gr\xf6\xdfe" in raw, True)
check("als UTF-8 gelesen", "Gr��e passt nicht" in raw.decode("utf-8", errors="replace"), True)

# -------------------------------------------------- Vereinbarung Kunde
section("Vereinbarung Kunde")
check("Tage vom 15.11.2025 bis 1.1.2026", (pd.Timestamp("2026-01-01") - pd.Timestamp("2025-11-15")).days, 47)
check("Tage vom 15.7. bis 15.11.", (pd.Timestamp("2025-11-15") - pd.Timestamp("2025-07-15")).days, 123)
per_day = orders.groupby("day").size()
miss_day = missing.groupby("day").size().reindex(per_day.index, fill_value=0)
before = (miss_day / per_day)[per_day.index < "2025-11-16"]
hit = before[before > 0]
check("Tage mit fehlerhafter Nummer bis 15.11.", len(hit), 24)
check("davon über 0.5 %", int((hit > 0.005).sum()), 21)
check("Tagesanteil kleinster Wert in %", round(hit.min() * 100, 2), 0.48)
check("Tagesanteil grösster Wert in %", round(hit.max() * 100, 2), 0.93)
k9_month = missing[missing["k9"]].groupby(miss_month[missing["k9"]]).size()
share_k9 = (k9_month / orders.groupby(month).size()).dropna()
check("höchster Monatsanteil nur K9 in %", round(share_k9.max() * 100, 2), 0.09)

# ------------------------------------------------------ Befunde einordnen
section("Befunde einordnen")
no_customer = ev["kunde_id"].isna() | (ev["kunde_id"] == "")
check("Ereignisse ohne kunde_id", int(no_customer.sum()), 224342)
check("Anteil in %", round(no_customer.mean() * 100, 1), 27.1)
known = set(ev.loc[~no_customer, "besucher_id"])
check("davon Besucher mit kunde_id in anderen Ereignissen", int(ev.loc[no_customer, "besucher_id"].isin(known).sum()), 0)
check("Besucher ohne jede kunde_id", ev["besucher_id"].nunique() - len(known), 99570)
orphans = lines[~lines["bestell_id"].isin(orders["bestell_id"])]
b99 = orphans["bestell_id"].str.startswith("B99")
check("Positionen ohne Bestellung", len(orphans), 141)
check("davon B99", int(b99.sum()), 18)
check("übrige", int((~b99).sum()), 123)
check("übrige: Bestellungen", orphans[~b99]["bestell_id"].nunique(), 92)
check("Bestelldatei 12.2. leer", (paths.SHOP_ORDERS / "bestellung_2025-02-12.csv").stat().st_size, 0)
check("höchste Bestellnummer", orders["bestell_id"].max(), "B0125224")
comma = lines["einzelpreis"].str.contains(",", na=False)
check("Einzelpreise mit Komma", int(comma.sum()), 12)
kept = valid[~valid["einzelpreis"].str.contains(",", na=False)]
check("Umsatz, wenn Kommazeilen verworfen", round(kept["revenue"].sum(), 2), 4298437.86)
beijing = latest[latest["ort"] == "Beijing"]
check("Kunden mit Ort Beijing", len(beijing), 2056)
check("davon Region Beijing", int((beijing["region"] == "Beijing").sum()), 206)
check("davon Region Shanghai", int((beijing["region"] == "Shanghai").sum()), 277)

# ------------------------------------------------- Umsatz je Land freigeben
section("Umsatz je Land freigeben")
legacy["revenue"] = pd.to_numeric(legacy["Quantity"]) * pd.to_numeric(legacy["Price"])
not_cancelled = legacy[~legacy["Invoice"].str.startswith("C")]
by_country = not_cancelled.groupby("Country")["revenue"].sum().round(2)
n_cust = legacy.dropna(subset=["CustomerID"]).groupby("Country")["CustomerID"].nunique()
n_cust = n_cust.reindex(by_country.index, fill_value=0)
check("Umsatz GBP ohne Stornozeilen", round(not_cancelled["revenue"].sum(), 2), 10005767.74)
check("Länder mit Kundennummer", int((n_cust > 0).sum()), 37)
check("Länder mit genau 1 Kundennummer", int((n_cust == 1).sum()), 9)
check("Länder mit 2 bis 4", int(n_cust.between(2, 4).sum()), 9)
check("Länder mit 5 oder mehr", int((n_cust >= 5).sum()), 19)
check("Hong Kong ohne Kundennummer", int(n_cust["Hong Kong"]), 0)
for country, cust, rev in [("United Kingdom", 3916, 8410475.87), ("Germany", 94, 220882.97),
                           ("France", 86, 202438.19), ("Netherlands", 9, 273718.32),
                           ("EIRE", 3, 276113.07), ("Singapore", 1, 21279.29),
                           ("Iceland", 1, 4085.18), ("Unspecified", 4, 4749.79),
                           ("European Community", 1, 1300.25), ("Hong Kong", 0, 15691.80)]:
    check(f"{country}: Kundennummern und Umsatz", [int(n_cust[country]), float(by_country[country])], [cust, rev])
check("zusammengefasst unter 5 Kundennummern", round(by_country[n_cust < 5].sum(), 2), 353651.22)
check("Zeilen nach der Regel", int((n_cust >= 5).sum()) + 1, 20)
top = (not_cancelled.dropna(subset=["CustomerID"]).groupby(["Country", "CustomerID"])["revenue"].sum()
       .groupby("Country").max())
top_share = (top / by_country.loc[top.index] * 100).round(1)
check("Netherlands: Anteil des grössten Kunden in %", float(top_share["Netherlands"]), 98.1)
check("Australia: Anteil des grössten Kunden in %", float(top_share["Australia"]), 90.2)
check("Länder ab 5 Kunden mit Anteil über 85 %", sorted(top_share[(n_cust.loc[top_share.index] >= 5) & (top_share > 85)].index), ["Australia", "Netherlands"])

finish()
