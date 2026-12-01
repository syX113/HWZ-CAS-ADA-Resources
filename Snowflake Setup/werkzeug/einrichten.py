#!/usr/bin/env python3
"""Richtet eine Snowflake-Instanz fuer den Kurs ein.

Der Ablauf je Instanz:
    1  Konto        Warehouse, Resource Monitor, Anmelderichtlinie
    2  Datenbanken  acht Datenbanken, Schemas, Dateiformate, Stage, Tabellen
    3  Anlieferung  die Dateien aus daten/ mit PUT in den Stage legen
    4  Laden        COPY INTO je Tabelle
    5  Benutzer     Rolle KURS und zwanzig Kursbenutzer
    6  Snowpark     Arbeitsdatenbank und zwei Nachweise
    7  Git          API-Integration und Git-Repository
    8  Abnahme      alle Kontrollwerte pruefen

Der Lauf ist wiederholbar. Die Tabellen werden mit CREATE OR REPLACE angelegt,
ein zweiter Lauf laedt also neu und verdoppelt nichts.

Aufruf:
    python werkzeug/einrichten.py --instanz teilnehmer-01
    python werkzeug/einrichten.py --instanz teilnehmer-01 --nur-abnahme

Das Passwort kommt aus der Umgebungsvariablen SNOWFLAKE_PASSWORT.
"""
from __future__ import annotations

import argparse
import os
import re
import sys
import time
from pathlib import Path

import yaml
from snowflake.connector import connect
from snowflake.connector.errors import Error as SnowflakeError

WURZEL = Path(__file__).resolve().parent.parent
SQL = WURZEL / "sql"
DATEN = WURZEL / "daten"

#  Reihenfolge der Skripte. Das Laden liegt zwischen Anlieferung und Benutzern,
#  weil die Snowpark-Probe bereits Daten voraussetzt.
SCHRITTE = [
    ("Konto", "00_konto.sql"),
    ("Datenbanken", "10_datenbanken.sql"),
    ("__anlieferung__", None),
    ("Laden", "20_laden.sql"),
    ("Benutzer", "30_benutzer.sql"),
    ("Snowpark", "40_snowpark.sql"),
    ("Git", "__git__"),
]


def anweisungen(text: str) -> list[str]:
    """Zerlegt ein Skript in einzelne Anweisungen.

    Semikolon trennt, ausser innerhalb eines $$-Blocks. Skriptbloecke fuer
    gespeicherte Prozeduren und Snowflake Scripting enthalten Semikolon.
    """
    teile, aktuell, im_block = [], [], False
    for zeile in text.splitlines():
        ohne_kommentar = zeile.split("--")[0] if zeile.lstrip().startswith("--") else zeile
        if ohne_kommentar.count("$$") % 2 == 1:
            im_block = not im_block
        aktuell.append(zeile)
        if not im_block and ohne_kommentar.rstrip().endswith(";"):
            teile.append("\n".join(aktuell))
            aktuell = []
    if aktuell:
        teile.append("\n".join(aktuell))
    return [t.strip().rstrip(";").strip() for t in teile
            if t.strip() and not _nur_kommentar(t)]


def _nur_kommentar(block: str) -> bool:
    for zeile in block.splitlines():
        z = zeile.strip()
        if z and not z.startswith("--"):
            return False
    return True


def einsetzen(text: str, werte: dict[str, str]) -> str:
    fehlend = {n for n in re.findall(r"\$\{(\w+)\}", text) if n not in werte}
    if fehlend:
        raise KeyError(f"Platzhalter ohne Wert: {', '.join(sorted(fehlend))}")
    for name, wert in werte.items():
        text = text.replace("${" + name + "}", str(wert))
    return text


def skript_ausfuehren(cur, pfad: Path, werte: dict[str, str], laut: bool) -> None:
    text = einsetzen(pfad.read_text(encoding="utf-8"), werte)
    for nr, anweisung in enumerate(anweisungen(text), start=1):
        kurz = " ".join(anweisung.split())[:88]
        if laut:
            print(f"      {nr:>3} {kurz}")
        try:
            cur.execute(anweisung)
        except SnowflakeError as fehler:
            print(f"\nFEHLER in {pfad.name}, Anweisung {nr}:\n{anweisung}\n"
                  f"{fehler}\n", file=sys.stderr)
            raise


def anliefern(cur, laut: bool) -> None:
    """Legt die Dateien aus daten/ in den Stage ANLIEFERUNG.

    PUT laedt je Verzeichnis in einen eigenen Pfad, damit die COPY-Anweisungen
    die Datei eindeutig ansprechen koennen. AUTO_COMPRESS ist ausgeschaltet:
    Die Dateien sind bereits gepackt, die kleinen Referenzdateien sollen es
    nicht werden.
    """
    verzeichnisse = sorted(p for p in DATEN.iterdir() if p.is_dir())
    if not verzeichnisse:
        raise FileNotFoundError(f"Keine Daten unter {DATEN}")
    for verzeichnis in verzeichnisse:
        dateien = sorted(p for p in verzeichnis.iterdir() if p.is_file())
        for datei in dateien:
            ziel = f"@REFERENZ.RAW.ANLIEFERUNG/{verzeichnis.name}"
            #  Rueckwaertsschraegstriche unter Windows vermeiden
            quelle = datei.resolve().as_posix()
            if laut:
                print(f"      PUT {verzeichnis.name}/{datei.name} "
                      f"({datei.stat().st_size/1e6:.1f} MB)")
            cur.execute(
                f"PUT 'file://{quelle}' {ziel} "
                f"AUTO_COMPRESS = FALSE OVERWRITE = TRUE PARALLEL = 8")


def abnahme(cur, werte: dict[str, str]) -> bool:
    text = einsetzen((SQL / "90_abnahme.sql").read_text(encoding="utf-8"), werte)
    ergebnis = None
    for anweisung in anweisungen(text):
        cur.execute(anweisung)
        if anweisung.lstrip().upper().startswith("WITH"):
            ergebnis = cur.fetchall()
    if ergebnis is None:
        raise RuntimeError("Das Abnahmeskript hat keine Ergebnismenge geliefert.")

    breite = max(len(str(z[0])) for z in ergebnis)
    fehler = 0
    for pruefung, erwartet, gemessen in ergebnis:
        stimmt = str(erwartet) == str(gemessen)
        if not stimmt:
            fehler += 1
        zeichen = "ok " if stimmt else "AB!"
        print(f"      {zeichen} {str(pruefung):<{breite}}  erwartet {erwartet:>18}"
              f"   gemessen {gemessen:>18}")
    print(f"\n      {len(ergebnis) - fehler} von {len(ergebnis)} Pruefungen bestanden.")
    return fehler == 0


def main() -> int:
    p = argparse.ArgumentParser(description=__doc__,
                                formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("--instanz", required=True, help="Kennung aus instanzen.yml")
    p.add_argument("--konfiguration", type=Path, default=WURZEL / "instanzen.yml")
    p.add_argument("--nur-abnahme", action="store_true",
                   help="Nichts anlegen, nur die Kontrollwerte pruefen")
    p.add_argument("--laut", action="store_true", help="Jede Anweisung ausgeben")
    a = p.parse_args()

    konfiguration = yaml.safe_load(a.konfiguration.read_text(encoding="utf-8"))
    vorgabe = konfiguration.get("vorgaben", {})
    instanzen = {i["kennung"]: i for i in konfiguration["instanzen"]}
    if a.instanz not in instanzen:
        print(f"FEHLER: Instanz {a.instanz} steht nicht in {a.konfiguration}.",
              file=sys.stderr)
        return 1
    instanz = instanzen[a.instanz]

    passwort = os.environ.get("SNOWFLAKE_PASSWORT")
    if not passwort:
        print("FEHLER: SNOWFLAKE_PASSWORT ist nicht gesetzt.", file=sys.stderr)
        return 1

    werte = {
        "WAREHOUSE": vorgabe.get("warehouse", "CAS_WH"),
        "WH_GROESSE": vorgabe.get("warehouse_groesse", "XSMALL"),
        "KREDIT_KONTINGENT": vorgabe.get("kredit_kontingent", 100),
        "BENUTZER_PRAEFIX": vorgabe.get("benutzer_praefix", "KURS"),
        "BENUTZER_PASSWORT": os.environ.get(
            "KURS_PASSWORT", vorgabe.get("benutzer_passwort", "")),
        "GIT_PRAEFIX": vorgabe.get("git_praefix", ""),
        "GIT_ORIGIN": vorgabe.get("git_origin", ""),
        "GIT_BENUTZER": os.environ.get("GIT_BENUTZER", vorgabe.get("git_benutzer", "")),
        "GIT_TOKEN": os.environ.get("GIT_TOKEN", ""),
    }
    if not werte["BENUTZER_PASSWORT"]:
        print("FEHLER: KURS_PASSWORT ist nicht gesetzt und steht auch nicht in "
              "den Vorgaben.", file=sys.stderr)
        return 1

    print(f"Instanz {instanz['kennung']}  Konto {instanz['konto']}  "
          f"Benutzer {instanz['benutzer']}")
    beginn = time.time()

    verbindung = connect(
        account=instanz["konto"],
        user=instanz["benutzer"],
        password=passwort,
        role="ACCOUNTADMIN",
        client_session_keep_alive=True,
        login_timeout=60,
    )
    try:
        cur = verbindung.cursor()
        if not a.nur_abnahme:
            for name, datei in SCHRITTE:
                t0 = time.time()
                if name == "__anlieferung__":
                    print("   Anlieferung")
                    anliefern(cur, a.laut)
                elif datei == "__git__":
                    #  Ein oeffentliches Repository braucht kein Secret; ein
                    #  Secret mit leerem Passwort waere nicht zulaessig.
                    oeffentlich = not werte["GIT_TOKEN"]
                    skript = "50_git_oeffentlich.sql" if oeffentlich else "50_git.sql"
                    print(f"   Git ({'oeffentliches' if oeffentlich else 'privates'} "
                          f"Repository)")
                    skript_ausfuehren(cur, SQL / skript, werte, a.laut)
                else:
                    print(f"   {name}")
                    skript_ausfuehren(cur, SQL / datei, werte, a.laut)
                print(f"      fertig in {time.time() - t0:.0f} s")
        print("   Abnahme")
        bestanden = abnahme(cur, werte)
    finally:
        verbindung.close()

    dauer = time.time() - beginn
    if bestanden:
        print(f"\nInstanz {instanz['kennung']} eingerichtet in {dauer/60:.1f} Minuten.")
        return 0
    print(f"\nInstanz {instanz['kennung']}: Abnahme fehlgeschlagen.", file=sys.stderr)
    return 1


if __name__ == "__main__":
    raise SystemExit(main())
