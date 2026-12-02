"""Rechnet alle Zahlen der Aufgaben und Lösungen von Tag 4 nach.

Dazu gehören die Zahlen der Kurzaufgaben, die nur auf den Folien stehen.

Aufruf im Repository-Ordner:
    .venv/bin/python "Lösungen/tag04_architektur_governance/check_figures.py"
Laufzeit unter einer Minute; Web-Events und Altsystem sind die grössten Dateien.
"""
from __future__ import annotations

import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2]))

import pandas as pd  # noqa: E402

from tools import paths  # noqa: E402
from tools.checks import check, finish  # noqa: E402
from tools.data import (read_articles, read_customers, read_events,  # noqa: E402
                        read_exchange_rates, read_legacy_invoices,
                        read_legacy_item_codes, read_order_lines, read_orders,
                        read_price_history, read_return_reasons, read_returns,
                        read_stock, to_number)

SNAPSHOTS = ["2025-03-15", "2025-07-15", "2025-11-15"]
CUTOFF = pd.Timestamp("2026-01-01T00:00:00Z")


def section(title: str) -> None:
    print(f"\n== {title} ==")


def hm(ts: pd.Timestamp) -> str:
    """Uhrzeit wie in den Aufgaben, etwa 5.37."""
    return f"{ts.hour}.{ts.minute:02d}"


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


def share(in_orders: pd.Series, in_missing: pd.Series) -> float:
    return round(int(in_missing.sum()) / int(in_orders.sum()) * 100, 2)


check("Anteil Jan bis Okt in %", share(month <= 10, miss_month <= 10), 0.05)
check("Anteil Nov in %", share(month == 11, miss_month == 11), 2.16)
check("Anteil Dez in %", share(month == 12, miss_month == 12), 16.50)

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
check("Anteil der Artikel mit Bestand in %", round(stock["artikel_id"].nunique() / len(articles) * 100, 1), 17.1)
check("Tage mit Daten", stock["datum"].nunique(), 357)
days_per_article = stock.groupby("artikel_id")["datum"].nunique()
check("jeder Artikel an allen 357 Tagen", bool((days_per_article == 357).all()), True)
check("Zeilen mit Bestand 0", int((pd.to_numeric(stock["bestand"]) == 0).sum()), 0)
check("Artikel ohne Bestandszeile", len(articles) - stock["artikel_id"].nunique(), 24127)

prices = read_price_history()
per_article = prices.groupby("artikel_id").size().value_counts().sort_index()
check("Preisstände", len(prices), 49429)
check("Artikel mit 1/2/3 Preisständen", per_article.tolist(), [13106, 11719, 4295])
check("Artikel mit mindestens einem Preisstand", prices["artikel_id"].nunique(), 29120)
check("gültige Positionen", len(valid), 71633)
check("Umsatz ohne Stornierungen", round(valid["revenue"].sum(), 2), 4299423.38)
fan = valid.merge(prices, on="artikel_id", how="inner")
check("Zeilen nach Join nur über artikel_id", len(fan), 121521)
check("Umsatz nach Join nur über artikel_id", round(fan["revenue"].sum(), 2), 7348742.74)
check("Stornierungen", round(order_lines["revenue"].sum() - valid["revenue"].sum(), 2), 740262.21)
stands = prices.assign(ab=pd.to_datetime(prices["gueltig_ab"])).sort_values(["artikel_id", "ab"])
stands["bis"] = stands.groupby("artikel_id")["ab"].shift(-1)
timed = valid.merge(stands, on="artikel_id", how="inner")
timed = timed[(timed["day"] >= timed["ab"]) & (timed["bis"].isna() | (timed["day"] < timed["bis"]))]
stands_per_line = timed.groupby(["bestell_id", "position_nr"]).size()
check("Join über artikel_id und Datum: Zeilen", len(timed), 71633)
check("jede Position trifft genau einen Preisstand", [len(stands_per_line), int(stands_per_line.max())], [71633, 1])
check("Umsatz nach Join über artikel_id und Datum", round(timed["revenue"].sum(), 2), 4299423.38)

# ------------------------------------------------------ Keys prüfen
section("Keys prüfen")
c11 = customers["2025-11-15"]
check("CRM 15.11.: Zeilen", len(c11), 94082)
check("CRM 15.11.: verschiedene kunde_id", c11["kunde_id"].nunique(), 94043)
dup11 = c11[c11.duplicated("kunde_id", keep=False)]
check("CRM 15.11.: doppelte Nummern", dup11["kunde_id"].nunique(), 39)
same_but_case = dup11.drop(columns=["name"]).assign(n=dup11["name"].str.upper())
check("Dubletten gleich bis auf Grossschreibung", int(same_but_case.duplicated(keep=False).sum()), 78)
check("Beispiel K000151", sorted(c11[c11["kunde_id"] == "K000151"]["name"]), ["KIMBERLY THOMAS", "Kimberly Thomas"])
check("Dubletten je Abzug", [int(customers[s].duplicated("kunde_id").sum()) for s in SNAPSHOTS], [37, 38, 39])

check("Preishistorie: verschiedene (artikel_id, gueltig_ab)",
      len(prices.drop_duplicates(["artikel_id", "gueltig_ab"])), 49429)
check("Preishistorie: verschiedene artikel_id", prices["artikel_id"].nunique(), 29120)
check("Preishistorie: verschiedene gueltig_ab", prices["gueltig_ab"].nunique(), 361)
check("Artikel mit mehr als einem Preisstand", int((prices.groupby("artikel_id").size() > 1).sum()), 16014)

check("Lager: verschiedene Tripel", len(stock.drop_duplicates(["artikel_id", "lager_id", "datum"])), 1782501)
check("Lager: verschiedene (artikel_id, datum)", len(stock.drop_duplicates(["artikel_id", "datum"])), 1782501)
check("Lager: Kombinationen Artikel und Lager", len(stock.drop_duplicates(["artikel_id", "lager_id"])), 4993)
article_warehouse = articles.set_index("artikel_id")["lager_id"]
stock_warehouse = stock.drop_duplicates("artikel_id").set_index("artikel_id")["lager_id"]
check("Lager wie im Artikelstamm", bool((stock_warehouse == article_warehouse.loc[stock_warehouse.index]).all()), True)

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

# ---------------------------------------------------- Session definieren
section("Session definieren")
events_raw = read_events(include_late=True)
check("Events roh", len(events_raw), 830157)
check("verschiedene event_id", events_raw["event_id"].nunique(), 828657)
dup_ev = events_raw[events_raw.duplicated("event_id", keep=False)]
check("event_id doppelt", dup_ev["event_id"].nunique(), 1500)
content = [c for c in events_raw.columns if c != "quelldatei"]
check("Kopien inhaltsgleich", len(dup_ev.drop_duplicates(content)), 1500)
late = dup_ev.groupby("event_id")["quelldatei"].apply(lambda s: s.str.startswith("nachlieferung").sum())
check("je Kopie genau einmal in einer Nachlieferung", bool((late == 1).all()), True)

ev = events_raw.drop_duplicates("event_id").copy()
ev["ts"] = pd.to_datetime(ev["zeitpunkt_utc"], utc=True)
january = ev[ev["ts"] >= CUTOFF]
check("Events aus dem Januar 2026", len(january), 250)
check("alle aus Nachlieferungen", bool(january["quelldatei"].str.startswith("nachlieferung").all()), True)
ev = ev[ev["ts"] < CUTOFF].sort_values(["besucher_id", "ts", "event_id"])
check("Events im Geschäftsjahr", len(ev), 828407)
gap = ev.groupby("besucher_id")["ts"].diff()
ev["rule_session"] = (gap.isna() | (gap > pd.Timedelta("30min"))).cumsum()
check("Sessions nach 30-Minuten-Regel", int(ev["rule_session"].nunique()), 206089)
check("Sessions laut sitzung_id", ev["sitzung_id"].nunique(), 184061)
split = ev.groupby("sitzung_id")["rule_session"].nunique()
check("sitzung_id, die die Regel teilt", int((split > 1).sum()), 34409)
check("davon in genau zwei Teile", int(split.max()), 2)
ev2 = ev.sort_values(["sitzung_id", "ts", "event_id"])
gap_in_session = ev2.groupby("sitzung_id")["ts"].diff()
after_gap = ev2[gap_in_session > pd.Timedelta("30min")]
check("Event nach der Lücke ist immer kasse", after_gap["typ"].unique().tolist(), ["kasse"])
hours = gap_in_session[gap_in_session > pd.Timedelta("30min")].dt.total_seconds() / 3600
check("Pause in Stunden, kürzeste und längste gerundet", [round(hours.min()), round(hours.max())], [24, 96])
multi = ev.groupby("rule_session").agg(ids=("sitzung_id", "nunique"), channels=("kanal", "nunique"))
check("Regel-Sessions mit mehreren sitzung_id", int((multi["ids"] > 1).sum()), 10141)
check("zusätzliche sitzung_id darin", int((multi["ids"] - 1).sum()), 12381)
check("darunter mit Kanalwechsel", int(((multi["ids"] > 1) & (multi["channels"] > 1)).sum()), 7351)
check("Überleitung von den sitzung_id zu den Sessions nach der Regel", 184061 + 34409 - 12381, 206089)
ex1 = ev[ev["sitzung_id"] == "S0005d109af"]
check("Beispiel V51b9cd1f: Events", len(ex1), 7)
check("Beispiel V51b9cd1f: Regel-Sessions", int(ex1["rule_session"].nunique()), 2)
ex1 = ex1.sort_values("ts")
check("Beispiel V51b9cd1f: Abfolge", ex1["typ"].tolist(),
      ["kategorie", "ansicht", "warenkorb", "kategorie", "ansicht", "warenkorb", "kasse"])
check("Beispiel V51b9cd1f: Zeiten",
      [str(ex1["ts"].iloc[0].date()), hm(ex1["ts"].iloc[0]), hm(ex1["ts"].iloc[5]),
       str(ex1["ts"].iloc[6].date()), hm(ex1["ts"].iloc[6])],
      ["2025-11-25", "22.50", "22.56", "2025-11-26", "22.56"])
ex2 = ev[(ev["besucher_id"] == "V0015f087")
         & ev["ts"].between(pd.Timestamp("2025-05-23T05:30:00Z"), pd.Timestamp("2025-05-23T06:15:00Z"))]
check("Beispiel V0015f087: Events", len(ex2), 25)
check("Beispiel V0015f087: sitzung_id", ex2["sitzung_id"].nunique(), 2)
check("Beispiel V0015f087: Regel-Sessions", int(ex2["rule_session"].nunique()), 1)
check("Beispiel V0015f087: Kanäle", sorted(ex2["kanal"].unique()), ["Adwords", "Facebook"])
parts = ex2.groupby("sitzung_id", sort=False).agg(n=("event_id", "size"), start=("ts", "min"), end=("ts", "max"),
                                                  channel=("kanal", "first"), last_type=("typ", "last"))
check("Beispiel V0015f087: beide Teile",
      [[sid, row.n, hm(row.start), hm(row.end), row.channel] for sid, row in zip(parts.index, parts.itertuples())],
      [["Sa7364ca459", 13, "5.37", "5.47", "Adwords"], ["S7506cefc1f", 12, "5.57", "6.12", "Facebook"]])
check("Beispiel V0015f087: letztes Event des ersten Teils", parts["last_type"].iloc[0], "kasse")
check("Beispiel V0015f087: Pause in Minuten",
      round((parts["start"].iloc[1] - parts["end"].iloc[0]).total_seconds() / 60, 1), 9.9)
check("Besucher", ev["besucher_id"].nunique(), 143698)
search = int((orders["kanal"] == "Search").sum())
check("Bestellungen Search", search, 40947)
check("Anteil Search in %", round(search / len(orders) * 100, 1), 70.5)
check("Differenz der Session-Zahlen", 206089 - 184061, 22028)

# ------------------------------------------------------- Golden Record
section("Golden Record")
k1 = all_customers[all_customers["kunde_id"] == "K035469"]
check("K035469: Zeilen", len(k1), 6)
check("K035469: Segmente je Abzug", k1.drop_duplicates("abzug")["segment"].tolist(), ["neu", "neu", "privat"])


def rows(frame: pd.DataFrame, columns: list[str]) -> list[list[str]]:
    return sorted(frame[columns].fillna("").astype(str).values.tolist())


lg = ["Lawrence Gonzalez", "LAWRENCE GONZALEZ"]
check("Fall 1: Tabelle", rows(k1, ["abzug", "name", "email", "alter", "ort", "segment"]),
      sorted([[a, n, "lawrencegonzalez@example.com", "64", "Beijing", s]
              for a, s in [("2025-03-15", "neu"), ("2025-07-15", "neu"), ("2025-11-15", "privat")] for n in lg]))
k2 = all_customers[all_customers["kunde_id"] == "K009622"]
check("K009622: Ort je Abzug", k2["ort"].fillna("").tolist(), ["Itingá do Pará", "Itingá do Pará", ""])
check("K009622: PLZ unverändert", k2["plz"].nunique(), 1)
check("Fall 2: Tabelle", rows(k2, ["abzug", "name", "ort", "plz", "region", "segment"]),
      [["2025-03-15", "Benjamin Stewart", "Itingá do Pará", "68633-000", "Pará", "neu"],
       ["2025-07-15", "Benjamin Stewart", "Itingá do Pará", "68633-000", "Pará", "privat"],
       ["2025-11-15", "Benjamin Stewart", "", "68633-000", "Pará", "privat"]])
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
check("Fall 3: Tabelle",
      rows(aaron_brown, ["kunde_id", "name", "email", "alter", "geschlecht", "ort", "land", "erfasst_am"]),
      [["K054655", "Aaron Brown", "aaronbrown@example.com", "38", "M", "Denton", "United States", "2022-06-01"],
       ["K099718", "Aaron Brown", "aaronbrown@example.com", "38", "M", "Taiyuan", "China", "2024-11-29"]])

# ------------------------------------------- Zuständigkeitstabelle prüfen
section("Zuständigkeitstabelle prüfen")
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
named = {"EIRE", "USA", "RSA", "Channel Islands", "European Community", "Unspecified"}
check("Bezeichnungen aus V4 im Altsystem", sorted(named & set(legacy["Country"])), sorted(named))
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
check("Monat mit dem höchsten Anteil", int(share_k9.idxmax()), 7)
check("Tage mit Bestellungen", len(per_day), 364)
check("Tage mit weniger als 200 Bestellungen", int((per_day < 200).sum()), 292)

# ------------------------------------------------------ Befunde einordnen
section("Befunde einordnen")
no_customer = ev["kunde_id"].isna() | (ev["kunde_id"] == "")
check("Events ohne kunde_id", int(no_customer.sum()), 224342)
check("Anteil in %", round(no_customer.mean() * 100, 1), 27.1)
known = set(ev.loc[~no_customer, "besucher_id"])
check("davon Besucher mit kunde_id in anderen Events", int(ev.loc[no_customer, "besucher_id"].isin(known).sum()), 0)
check("Besucher ohne jede kunde_id", ev["besucher_id"].nunique() - len(known), 99570)
orphans = lines[~lines["bestell_id"].isin(orders["bestell_id"])]
b99 = orphans["bestell_id"].str.startswith("B99")
check("Positionen ohne Bestellung", len(orphans), 141)
check("davon B99", int(b99.sum()), 18)
check("übrige", int((~b99).sum()), 123)
check("übrige: Bestellungen", orphans[~b99]["bestell_id"].nunique(), 92)
feb12 = read_order_lines("2025-02-12", "2025-02-12")
check("Positionsdatei 12.2.: alle ohne Bestellung", bool((~feb12["bestell_id"].isin(orders["bestell_id"])).all()), True)
feb12_regular = feb12[~feb12["bestell_id"].str.startswith("B99")]
check("Positionsdatei 12.2. ohne B99: Positionen und Bestellungen",
      [len(feb12_regular), feb12_regular["bestell_id"].nunique()], [123, 92])
check("übrige verwaiste Positionen alle vom 12.2.",
      bool(orphans[~b99]["bestell_id"].isin(feb12_regular["bestell_id"]).all()), True)
check("Bestelldatei 12.2. leer", (paths.SHOP_ORDERS / "bestellung_2025-02-12.csv").stat().st_size, 0)
check("höchste Bestellnummer", orders["bestell_id"].max(), "B0125224")
comma = lines["einzelpreis"].str.contains(",", na=False)
check("Einzelpreise mit Komma", int(comma.sum()), 12)
kept = valid[~valid["einzelpreis"].str.contains(",", na=False)]
check("Beispiel 19,67 unter den Kommazeilen", "19,67" in set(lines.loc[comma, "einzelpreis"]), True)
check("Umsatz, wenn Kommazeilen verworfen", round(kept["revenue"].sum(), 2), 4298437.86)
check("fehlender Umsatz", round(valid["revenue"].sum() - kept["revenue"].sum(), 2), 985.52)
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
check("Hong Kong: Rechnungszeilen", int((legacy["Country"] == "Hong Kong").sum()), 288)
check("Länder neben den zehn der Tabelle", legacy["Country"].nunique() - 10, 28)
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


# ======================================== Kurzaufgaben, nur auf den Folien
section("Kurzaufgabe: Entitätstyp, Attribut oder Beziehung")
caps = articles.set_index("artikel_id").loc[["A13842", "A13928"]]
check("A13842 und A13928: Farbe der Twill Cap",
      caps["bezeichnung"].str.extract(r"Twill Cap\W+(\w+)")[0].tolist(), ["Navy", "Putty"])
check("A13842 und A13928: Listenpreis", caps["listenpreis"].tolist(), ["6.25", "5.95"])
returns = read_returns()
check("Rücksendungen", len(returns), 8581)
check("davon mit Grund G1", int((returns["grund_id"] == "G1").sum()), 1440)
reasons = read_return_reasons()
check("Retourengründe", reasons["grund_id"].tolist(), ["G1", "G2", "G3", "G4", "G5", "G6"])
check("Obergruppen", reasons["obergruppe"].nunique(), 5)
check("Obergruppe von G1", reasons.set_index("grund_id").loc["G1", "obergruppe"], "Passform")
check("jeder Artikel in genau einem Verteilzentrum",
      bool(articles["artikel_id"].is_unique and articles["lager_id"].notna().all()), True)

section("Kurzaufgabe: Aussagen zu Keys")
same = lines[lines.duplicated(["bestell_id", "artikel_id"], keep=False)]
check("Bestellungen mit demselben Artikel in zwei Positionen", same["bestell_id"].nunique(), 3)
check("Beispiel B0011820", same.loc[same["bestell_id"] == "B0011820", "artikel_id"].tolist(), ["A21845", "A21845"])
check("Status von B0011820", orders.loc[orders["bestell_id"] == "B0011820", "status"].tolist(), ["versandt"])
history = all_customers[all_customers["kunde_id"] == "K000325"].drop_duplicates("abzug").sort_values("abzug")
check("K000325: Segmente je Abzug", history["segment"].tolist(), ["neu", "privat", "geschaeft"])
check("Bestellnummern im Shop eindeutig", bool(orders["bestell_id"].is_unique), True)
check("B0005510 im Shop", int((orders["bestell_id"] == "B0005510").sum()), 1)

section("Kurzaufgabe: Wer entscheidet über die britischen Daten")
rates = pd.Series({pd.Timestamp(k): v["CHF"] for k, v in read_exchange_rates()["rates"].items()}).sort_index()
uk = not_cancelled.assign(day=pd.to_datetime(not_cancelled["InvoiceDate"]).dt.normalize())
calendar = pd.date_range(min(rates.index.min(), uk["day"].min()), max(rates.index.max(), uk["day"].max()))
daily_rate = rates.reindex(calendar).ffill().bfill()   # Wochenende und Feiertag: letzter Kurs
uk_chf = (uk["revenue"] * uk["day"].map(daily_rate)).sum()
check("Altsystem: Umsatz in Mio. CHF zu Tageskursen", round(uk_chf / 1e6, 1), 10.9)
check("Shop: Umsatz in Mio. CHF", round(valid["revenue"].sum() / 1e6, 1), 4.3)
check("Verhältnis zum Shop", round(uk_chf / valid["revenue"].sum(), 2), 2.53)
check("Kategorien im PIM", articles["kategorie"].nunique(), 26)
check("Artikelnummern in den Rechnungszeilen", legacy["StockCode"].nunique(), 4067)
item_codes = read_legacy_item_codes().set_index("StockCode")["Bezeichnung"].str.strip()
check("Artikelcode 10002", item_codes["10002"], "INFLATABLE POLITICAL GLOBE")
check("Artikelcode 85123A in den Rechnungszeilen",
      "WHITE HANGING HEART T-LIGHT HOLDER" in set(legacy.loc[legacy["StockCode"] == "85123A", "Description"].str.strip()),
      True)
check("Rechnungszeilen ohne Kundennummer", int(legacy["CustomerID"].isna().sum()), 127216)
check("Anteil in %", round(legacy["CustomerID"].isna().mean() * 100, 1), 24.6)

section("Kurzaufgabe: Kundenauszug für eine Agentur")
check("alle Kunden aus dem Abzug vom 15.11.", latest["abzug"].unique().tolist(), ["2025-11-15"])
check("Werte von segment", latest["segment"].nunique(), 4)
size_country = latest.groupby(["land", "alter", "geschlecht"])["kunde_id"].transform("size")
check("allein in land, alter, geschlecht", int((size_country == 1).sum()), 63)
check("davon je Land", latest[size_country == 1]["land"].value_counts().to_dict(),
      {"Poland": 42, "Colombia": 15, "Austria": 2, "Deutschland": 2, "España": 2})
size_zip = latest.groupby(["plz", "alter", "geschlecht"])["kunde_id"].transform("size")
check("allein in plz, alter, geschlecht", int((size_zip == 1).sum()), 83131)
check("Anteil in %", round((size_zip == 1).mean() * 100, 1), 88.4)
extract = latest[["kunde_id", "land", "alter", "geschlecht", "segment"]].copy()
order_count = orders.groupby("kunde_id").size()
sales = (valid.merge(orders[["bestell_id", "kunde_id"]], on="bestell_id")
         .groupby("kunde_id")["revenue"].sum())
extract["orders_2025"] = extract["kunde_id"].map(order_count).fillna(0).astype(int)
extract["sales_exact"] = extract["kunde_id"].map(sales).fillna(0).round(2)
extract["sales_100"] = (extract["sales_exact"] / 100).round().astype(int) * 100
attrs = ["land", "alter", "geschlecht", "segment", "orders_2025"]
size_rounded = extract.groupby(attrs + ["sales_100"])["kunde_id"].transform("size")
size_exact = extract.groupby(attrs + ["sales_exact"])["kunde_id"].transform("size")
check("eindeutig mit Umsatz auf 100 gerundet", int((size_rounded == 1).sum()), 6533)
check("Anteil in %", round((size_rounded == 1).mean() * 100, 1), 6.9)
check("eindeutig mit Umsatz auf den Rappen", int((size_exact == 1).sum()), 36654)
check("Anteil in %", round((size_exact == 1).mean() * 100, 1), 39.0)

section("Kurzaufgabe: Einführungstext prüfen")
check("Bestellungen am 11.2., 12.2. und 13.2.",
      [int((orders["day"] == d).sum()) for d in ["2025-02-11", "2025-02-12", "2025-02-13"]], [107, 0, 100])
check("12.2.2025 ist ein Mittwoch", pd.Timestamp("2025-02-12").day_name(), "Wednesday")
check("Positionen mit Menge 0", int((lines["qty"] == 0).sum()), 6)

finish()
