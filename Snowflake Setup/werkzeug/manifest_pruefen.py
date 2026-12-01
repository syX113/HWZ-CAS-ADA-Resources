#!/usr/bin/env python3
"""Prueft die Dateien unter daten/ gegen MANIFEST.json.

Die Pruefung laeuft vor jedem Ladelauf. Sie stellt sicher, dass der Bestand im
Repository unveraendert ist und dass keine Datei fehlt oder beim Auschecken
beschaedigt wurde. Ohne diese Pruefung wuerde eine stillschweigend veraenderte
Datei erst in der Abnahme auffallen, dann aber ohne Hinweis auf die Ursache.
"""
from __future__ import annotations

import hashlib
import json
import sys
from pathlib import Path

WURZEL = Path(__file__).resolve().parent.parent
DATEN = WURZEL / "daten"


def pruefsumme(pfad: Path) -> str:
    h = hashlib.sha256()
    with pfad.open("rb") as f:
        for block in iter(lambda: f.read(1 << 20), b""):
            h.update(block)
    return h.hexdigest()


def main() -> int:
    manifest_pfad = DATEN / "MANIFEST.json"
    if not manifest_pfad.exists():
        print(f"FEHLER: {manifest_pfad} fehlt.", file=sys.stderr)
        return 1

    manifest = json.loads(manifest_pfad.read_text(encoding="utf-8"))
    fehler = 0
    gesamt_bytes = 0

    for eintrag in manifest["dateien"]:
        pfad = DATEN / eintrag["datei"]
        if not pfad.exists():
            print(f"  FEHLT     {eintrag['datei']}", file=sys.stderr)
            fehler += 1
            continue
        groesse = pfad.stat().st_size
        gesamt_bytes += groesse
        if groesse != eintrag["bytes"]:
            print(f"  GROESSE   {eintrag['datei']}: {groesse} statt "
                  f"{eintrag['bytes']} Byte", file=sys.stderr)
            fehler += 1
            continue
        if pruefsumme(pfad) != eintrag["sha256"]:
            print(f"  PRUEFSUMME {eintrag['datei']} weicht ab", file=sys.stderr)
            fehler += 1

    if fehler:
        print(f"\n{fehler} von {len(manifest['dateien'])} Dateien fehlerhaft.",
              file=sys.stderr)
        return 1
    print(f"{len(manifest['dateien'])} Dateien geprueft, "
          f"{gesamt_bytes/1e6:.1f} MB, alle unveraendert.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
