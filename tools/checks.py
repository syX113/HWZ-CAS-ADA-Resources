"""Vergleich mit Kontrollwerten.

check() vergleicht ein eigenes Ergebnis mit dem erwarteten Wert und meldet
das Ergebnis lesbar. Ein Notebook bricht dabei nicht ab; ein Skript kann mit
finish() einen Rückgabewert setzen.
"""
from __future__ import annotations

import sys
from decimal import Decimal

_failures: list[str] = []


def check(label: str, actual, expected, tolerance: float = 0) -> bool:
    """Vergleicht einen berechneten Wert mit seinem Kontrollwert."""
    numeric = all(isinstance(v, (int, float, Decimal)) and not isinstance(v, bool)
                  for v in (actual, expected))
    if numeric:
        ok = abs(Decimal(str(actual)) - Decimal(str(expected))) <= Decimal(str(tolerance))
    else:
        ok = actual == expected
    if ok:
        print(f"OK         {label}: {actual}")
    else:
        _failures.append(label)
        print(f"Abweichung {label}: erhalten {actual}, erwartet {expected}")
    return ok


def finish() -> None:
    """Schlussmeldung für Skripte: Rückgabewert 1, wenn ein Wert abweicht."""
    if _failures:
        print(f"\n{len(_failures)} Kontrollwert(e) nicht erreicht")
        sys.exit(1)
    print("\nAlle Kontrollwerte erreicht")
