"""Zentrale Pfade des Repositorys.

Alle Übungen holen ihre Verzeichnisse von hier. Damit laufen Notebooks und
Skripte unabhängig davon, aus welchem Ordner sie gestartet werden.
"""
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

# Datenbestand 2025: dieselben Daten für alle Kurstage
DATA = ROOT / "daten"

SHOP_ORDERS = DATA / "shop" / "bestellung"
SHOP_ORDER_LINES = DATA / "shop" / "bestellposition"
CRM = DATA / "crm"
PIM = DATA / "pim"
STOCK = DATA / "lager"
RETURNS = DATA / "retoure"
LEGACY = DATA / "altsystem"
WEB = DATA / "web"
REFERENCE = DATA / "referenz"

# Ablage für eigene Ergebnisse; wird nicht versioniert
OUTPUT = ROOT / "ausgabe"
