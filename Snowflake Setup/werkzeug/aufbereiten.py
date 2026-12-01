#!/usr/bin/env python3
"""Bereitet den Kursstand zu ladefertigen Dateien fuer Snowflake auf.

Aus den 840 Einzeldateien des Kursstands entsteht je Zieltabelle eine gepackte
Datei. Tabellen, deren Quelle aus mehreren Dateien besteht, erhalten eine
vorangestellte Spalte quelldatei; damit bleibt die Herkunft in der Rohschicht
nachvollziehbar, obwohl nur noch eine Datei geladen wird.

Die beiden Latin-1-Dateien werden unveraendert uebernommen. Ihre Kodierung ist
eine gesetzte Schwierigkeit des Kurses und wird beim Laden ueber ein eigenes
Dateiformat aufgeloest, nicht durch Umwandeln.

Der Kursstand darf ungepackt (.csv, .jsonl) oder gepackt (.csv.gz, .jsonl.gz)
vorliegen, so wie im Ordner daten/ des Kursrepositorys. Die Spalte quelldatei
traegt immer den Namen ohne .gz. Die gepackten Zieldateien werden ohne
Zeitstempel geschrieben; zwei Laeufe ergeben dieselben Pruefsummen.

Aufruf (im Ordner "Snowflake Setup"):
    python werkzeug/aufbereiten.py --kursstand ../daten --ziel daten
"""
from __future__ import annotations

import argparse
import csv
import glob
import gzip
import hashlib
import io
import json
import os
import shutil
import sys
from pathlib import Path

# Zieltabelle -> (Verzeichnismuster, Dateiendung, quelldatei-Spalte noetig)
TABELLEN = [
    ("shop",      "bestellung",     "shop/bestellung/bestellung_*.csv",           True),
    ("shop",      "bestellposition","shop/bestellposition/bestellposition_*.csv", True),
    ("crm",       "kunde",          "crm/kunde_*.csv",                            True),
    ("pim",       "artikel",        "pim/artikel.csv",                            False),
    ("pim",       "preishistorie",  "pim/preishistorie.csv",                      False),
    ("lager",     "bestand",        "lager/bestand_*.csv",                        True),
    ("retoure",   "retoure",        "retoure/retoure.csv",                        False),
    ("altsystem", "rechnungszeile", "altsystem/rechnungszeile.csv",               False),
]

# Dateien, die unveraendert uebernommen werden (Kodierung oder Format erhalten)
UNVERAENDERT = [
    ("altsystem", "altsystem/artikelcode.csv"),
    ("referenz",  "referenz/lager.csv"),
    ("referenz",  "referenz/kanal.csv"),
    ("referenz",  "referenz/retourengrund.csv"),
    ("referenz",  "referenz/feiertage_ch_2025.json"),
    ("referenz",  "referenz/feiertage_gb_2025.json"),
    ("referenz",  "referenz/wechselkurs_gbp_2025.json"),
]

JSONL = [("web", "event", ["web/erstlieferung/*.jsonl", "web/nachlieferung_*.jsonl"])]


def pruefsumme(pfad: Path) -> str:
    h = hashlib.sha256()
    with pfad.open("rb") as f:
        for block in iter(lambda: f.read(1 << 20), b""):
            h.update(block)
    return h.hexdigest()


def quellen_finden(kursstand: Path, muster: str) -> list[Path]:
    """Findet die Quelldateien eines Musters, ungepackt oder gepackt."""
    treffer = set(glob.glob(str(kursstand / muster))) | set(glob.glob(str(kursstand / muster) + ".gz"))
    return sorted(Path(x) for x in treffer)


def quellname(pfad: Path) -> str:
    """Dateiname ohne .gz, so wie ihn die Quelle geliefert hat."""
    return pfad.name[:-3] if pfad.name.endswith(".gz") else pfad.name


def lesen(pfad: Path, **kw):
    """Oeffnet eine Quelldatei als Text, gepackt oder ungepackt."""
    if pfad.name.endswith(".gz"):
        return gzip.open(pfad, "rt", encoding="utf-8", **kw)
    return pfad.open(encoding="utf-8", **kw)


def schreiben(ziel: Path, **kw):
    """Gepackte Zieldatei ohne Zeitstempel und Dateinamen im Kopf (reproduzierbar)."""
    roh = open(ziel, "wb")
    gz = gzip.GzipFile(filename="", mode="wb", fileobj=roh, compresslevel=9, mtime=0)
    text = io.TextIOWrapper(gz, encoding="utf-8", **kw)
    text._roh = roh   # offen halten, bis der Text geschlossen ist
    return text


def csv_zusammenfuehren(quellen: list[Path], ziel: Path, mit_quelldatei: bool) -> int:
    """Fuehrt CSV-Dateien mit gleichem Kopf zu einer gepackten Datei zusammen."""
    ziel.parent.mkdir(parents=True, exist_ok=True)
    zeilen = 0
    kopf_geschrieben = False
    aus = schreiben(ziel, newline="")
    try:
        schreiber = csv.writer(aus, delimiter=";", lineterminator="\n")
        for pfad in quellen:
            if pfad.stat().st_size == 0:      # leere Tagesdatei des Kursstands
                continue
            with lesen(pfad, newline="") as ein:
                leser = csv.reader(ein, delimiter=";")
                kopf = next(leser)
                if not kopf_geschrieben:
                    schreiber.writerow((["quelldatei"] if mit_quelldatei else []) + kopf)
                    kopf_geschrieben = True
                for zeile in leser:
                    schreiber.writerow(([quellname(pfad)] if mit_quelldatei else []) + zeile)
                    zeilen += 1
    finally:
        aus.close()
        aus._roh.close()
    return zeilen


def jsonl_zusammenfuehren(quellen: list[Path], ziel: Path) -> int:
    """Fuehrt JSON-Lines zusammen und haengt die Herkunftsdatei an jeden Satz.

    Der Satz bleibt unveraendert; quelldatei wird als zusaetzlicher Schluessel
    ergaenzt, damit die Rohschicht die Lieferung belegen kann.
    """
    ziel.parent.mkdir(parents=True, exist_ok=True)
    zeilen = 0
    aus = schreiben(ziel)
    try:
        for pfad in quellen:
            with lesen(pfad) as ein:
                for satz in ein:
                    satz = satz.strip()
                    if not satz:
                        continue
                    d = json.loads(satz)
                    d["quelldatei"] = quellname(pfad)
                    aus.write(json.dumps(d, ensure_ascii=False) + "\n")
                    zeilen += 1
    finally:
        aus.close()
        aus._roh.close()
    return zeilen


def main() -> int:
    p = argparse.ArgumentParser(description=__doc__,
                                formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("--kursstand", type=Path, required=True,
                   help="Verzeichnis mit dem entpackten Kursstand")
    p.add_argument("--ziel", type=Path, required=True,
                   help="Zielverzeichnis fuer die ladefertigen Dateien")
    a = p.parse_args()

    if not (a.kursstand / "LIESMICH.md").exists():
        print(f"FEHLER: {a.kursstand} sieht nicht nach einem Kursstand aus.",
              file=sys.stderr)
        return 1

    a.ziel.mkdir(parents=True, exist_ok=True)
    bericht: list[dict] = []

    print("CSV-Tabellen zusammenfuehren")
    for system, tabelle, muster, mit_quelldatei in TABELLEN:
        quellen = quellen_finden(a.kursstand, muster)
        if not quellen:
            print(f"  FEHLER: keine Quelle fuer {system}.{tabelle} ({muster})",
                  file=sys.stderr)
            return 1
        ziel = a.ziel / system / f"{tabelle}.csv.gz"
        n = csv_zusammenfuehren(quellen, ziel, mit_quelldatei)
        bericht.append({"system": system, "tabelle": tabelle, "zeilen": n,
                        "dateien": len(quellen), "datei": str(ziel.relative_to(a.ziel)),
                        "bytes": ziel.stat().st_size,
                        "sha256": pruefsumme(ziel)})
        print(f"  {system}.{tabelle:<16} {n:>9,} Zeilen aus {len(quellen):>3} Dateien"
              f"  {ziel.stat().st_size/1e6:6.1f} MB")

    print("JSON-Lines zusammenfuehren")
    for system, tabelle, muster_liste in JSONL:
        quellen: list[Path] = []
        for muster in muster_liste:
            quellen += quellen_finden(a.kursstand, muster)
        ziel = a.ziel / system / f"{tabelle}.jsonl.gz"
        n = jsonl_zusammenfuehren(quellen, ziel)
        bericht.append({"system": system, "tabelle": tabelle, "zeilen": n,
                        "dateien": len(quellen), "datei": str(ziel.relative_to(a.ziel)),
                        "bytes": ziel.stat().st_size,
                        "sha256": pruefsumme(ziel)})
        print(f"  {system}.{tabelle:<16} {n:>9,} Zeilen aus {len(quellen):>3} Dateien"
              f"  {ziel.stat().st_size/1e6:6.1f} MB")

    print("Unveraenderte Dateien uebernehmen")
    for system, muster in UNVERAENDERT:
        quelle = a.kursstand / muster
        ziel = a.ziel / system / quelle.name
        ziel.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(quelle, ziel)
        bericht.append({"system": system, "tabelle": quelle.stem, "zeilen": None,
                        "dateien": 1, "datei": str(ziel.relative_to(a.ziel)),
                        "bytes": ziel.stat().st_size,
                        "sha256": pruefsumme(ziel)})
        print(f"  {system}/{quelle.name:<28} {ziel.stat().st_size/1e3:8.1f} kB")

    (a.ziel / "MANIFEST.json").write_text(
        json.dumps({"beschreibung": "Ladefertige Dateien des Kursstands 2025",
                    "dateien": bericht}, ensure_ascii=False, indent=1),
        encoding="utf-8")

    gesamt = sum(x["bytes"] for x in bericht)
    print(f"\n{len(bericht)} Dateien, {gesamt/1e6:.1f} MB, MANIFEST.json geschrieben.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
